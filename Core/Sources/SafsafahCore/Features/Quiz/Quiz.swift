import Foundation

public let quizSteps = 3
public let allergiesMax = 200
private let previewCount = 4
private let routinePreviewCount = 3

/// The backend keeps skin, hair and lip concerns in one list. These are the skin ones, most common first.
private let skinConcernIds = [1, 19, 4, 5, 6, 7, 2, 15, 13, 18, 10, 29, 37, 34]

public struct QuizOptions: Equatable, Sendable {
    public let skinTypes, concerns, ingredients: [FilterOption]
}

public struct QuizAnswers: Equatable, Sendable {
    public var skinTypeId: Int?
    public var concernIds, preferredIds, avoidedIds: Set<Int>
    public var allergies: String

    public init(
        skinTypeId: Int? = nil, concernIds: Set<Int> = [], preferredIds: Set<Int> = [],
        avoidedIds: Set<Int> = [], allergies: String = ""
    ) {
        self.skinTypeId = skinTypeId
        self.concernIds = concernIds
        self.preferredIds = preferredIds
        self.avoidedIds = avoidedIds
        self.allergies = allergies
    }

    /// Enough to match products: a skin type and at least one concern.
    public var isComplete: Bool { skinTypeId != nil && !concernIds.isEmpty }

    /// The first two steps need an answer; ingredients are optional.
    public func canLeave(_ step: Int) -> Bool {
        switch step {
        case 0: return skinTypeId != nil
        case 1: return !concernIds.isEmpty
        default: return true
        }
    }
}

/// A quiz in progress, or finished by a shopper who has not signed in yet.
public struct QuizDraft: Equatable, Sendable {
    public var answers: QuizAnswers
    public var step: Int
    /// Results were reached, so the answers are waiting to be saved to an account.
    public var finished: Bool
    public init(_ answers: QuizAnswers, step: Int, finished: Bool) {
        self.answers = answers
        self.step = step
        self.finished = finished
    }
}

public final class QuizDraftStore {
    private let defaults: UserDefaults
    private static let key = "quiz.draft"

    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    public func read() -> QuizDraft? {
        guard let saved = defaults.dictionary(forKey: Self.key) else { return nil }
        func ids(_ name: String) -> Set<Int> { Set(saved[name] as? [Int] ?? []) }
        let answers = QuizAnswers(
            skinTypeId: saved["skin_type"] as? Int, concernIds: ids("concerns"),
            preferredIds: ids("preferred"), avoidedIds: ids("avoided"),
            allergies: String((saved["allergies"] as? String ?? "").prefix(allergiesMax))
        )
        return QuizDraft(
            answers, step: min(max(saved["step"] as? Int ?? 0, 0), quizSteps - 1),
            finished: (saved["finished"] as? Bool ?? false) && answers.isComplete
        )
    }

    public func write(_ draft: QuizDraft) {
        var saved: [String: Any] = [
            "concerns": Array(draft.answers.concernIds), "preferred": Array(draft.answers.preferredIds),
            "avoided": Array(draft.answers.avoidedIds), "allergies": draft.answers.allergies,
            "step": draft.step, "finished": draft.finished,
        ]
        saved["skin_type"] = draft.answers.skinTypeId
        defaults.set(saved, forKey: Self.key)
    }

    public func clear() { defaults.removeObject(forKey: Self.key) }
}

public enum QuizMatches: Equatable, Sendable {
    case loading, failed
    /// `filters` produced `products`, so "see all" shows the same set. `relaxed`: only concerns were used.
    case ready(products: [Product], total: Int, filters: CatalogFilters, relaxed: Bool)
}

public struct QuizState: Equatable, Sendable {
    public var options: QuizOptions?
    public var loadFailed = false
    public var step = 0
    public var answers = QuizAnswers()
    public var showResults = false
    public var saved = false
    public var saving = false
    public var saveFailed = false
    public var matches = QuizMatches.loading
    /// Empty while loading, when none fit, or when the request fails.
    public var routines: [RoutineSummary] = []
}

/// The quiz's behavior; the app's view model mirrors `state` through `onChange`.
@MainActor
public final class QuizModel {
    public private(set) var state = QuizState() {
        didSet { onChange?(state) }
    }
    public var onChange: ((QuizState) -> Void)?

    private let api: APIClient
    private let routines: RoutineRepository
    private let drafts: QuizDraftStore
    private let session: SessionManager
    private let filterOptions: () async throws -> FilterOptions
    private let matchProducts: (ProductQuery) async throws -> ProductPage
    private var wasLoggedIn = false
    private var matchTask: Task<Void, Never>?
    private var advanceTask: Task<Void, Never>?

    public init(
        api: APIClient, routines: RoutineRepository, drafts: QuizDraftStore, session: SessionManager,
        filterOptions: @escaping () async throws -> FilterOptions,
        matchProducts: @escaping (ProductQuery) async throws -> ProductPage
    ) {
        self.api = api
        self.routines = routines
        self.drafts = drafts
        self.session = session
        self.filterOptions = filterOptions
        self.matchProducts = matchProducts
        // A finished quiz reopens on its results.
        if let draft = drafts.read() {
            state.answers = draft.answers
            state.step = draft.step
            state.showResults = draft.finished
        }
        if state.showResults { loadMatches() }
        session.observe { [weak self] auth in
            Task { @MainActor in self?.loginChanged(auth.isLoggedIn) }
        }
        loginChanged(session.isLoggedIn)
    }

    /// A guest's finished quiz goes to their account the moment they sign in.
    private func loginChanged(_ loggedIn: Bool) {
        guard loggedIn != wasLoggedIn else { return }
        wasLoggedIn = loggedIn
        if loggedIn && state.showResults && !state.saved && state.answers.isComplete { finish() }
    }

    public func loadOptions() async {
        guard state.options == nil else { return }
        state.loadFailed = false
        do {
            // The public filter lists, not /beauty-questionnaire, which guests are refused.
            let all = try await filterOptions()
            let skinTypes = all.skinTypes.filter {
                $0.nameEn.trimmed.range(of: "^(Dry|Oily|Combination|Normal|Sensitive) Skin$",
                                        options: [.regularExpression, .caseInsensitive]) != nil
            }
            let concerns = skinConcernIds.compactMap { id in all.skinConcerns.first { $0.id == id } }
            state.options = QuizOptions(
                skinTypes: skinTypes.isEmpty ? all.skinTypes : skinTypes,
                concerns: concerns.isEmpty ? all.skinConcerns : concerns,
                ingredients: all.activeIngredients
            )
        } catch {
            state.loadFailed = true
        }
    }

    public func selectSkinType(_ id: Int) {
        answer { $0.skinTypeId = id }
        // Wait a beat so the choice is seen before the next question.
        advanceTask?.cancel()
        advanceTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 260_000_000)
            guard let self, !Task.isCancelled else { return }
            if self.state.step == 0 { self.state.step = 1 }
            self.persist()
        }
    }

    public func toggleConcern(_ id: Int) { answer { $0.concernIds.formSymmetricDifference([id]) } }

    /// An ingredient is either wanted or avoided, never both.
    public func togglePreferred(_ id: Int) {
        answer {
            $0.preferredIds.formSymmetricDifference([id])
            $0.avoidedIds.remove(id)
        }
    }

    public func toggleAvoided(_ id: Int) {
        answer {
            $0.avoidedIds.formSymmetricDifference([id])
            $0.preferredIds.remove(id)
        }
    }

    public func setAllergies(_ text: String) { answer { $0.allergies = String(text.prefix(allergiesMax)) } }

    public func goToStep(_ step: Int) {
        state.step = min(max(step, 0), quizSteps - 1)
        state.saveFailed = false
        persist()
    }

    /// Shows the matches. Signed-in answers are saved to the profile first; a guest's wait on the phone.
    public func finish() {
        let answers = state.answers
        guard let skinTypeId = answers.skinTypeId else { return goToStep(0) }
        if answers.concernIds.isEmpty { return goToStep(1) }
        if state.saving { return }
        guard session.isLoggedIn else {
            state.showResults = true
            state.saved = false
            persist()
            loadMatches()
            return
        }
        state.saving = true
        state.saveFailed = false
        Task {
            do {
                _ = try await api.storeBeautyProfile(StoreBeautyProfileDTO(
                    skinTypeId: skinTypeId, skinConcernIds: Array(answers.concernIds),
                    allergies: answers.allergies.nonBlank,
                    preferredIngredientIds: Array(answers.preferredIds),
                    avoidedIngredientIds: Array(answers.avoidedIds)
                ))
                state.saving = false
                state.saved = true
                state.showResults = true
                drafts.clear()
                loadMatches()
            } catch {
                state.saving = false
                state.saveFailed = true
            }
        }
    }

    public func loadMatches() {
        guard let skinTypeId = state.answers.skinTypeId else { return }
        let concerns = state.answers.concernIds
        let saved = state.saved
        matchTask?.cancel()
        state.matches = .loading
        matchTask = Task { [weak self] in
            let both = CatalogFilters(skinTypeIds: [skinTypeId], concernIds: concerns)
            // A saved profile also ranks by ingredients; try that first, then plainer matches.
            var recommended = both
            recommended.recommended = true
            var concernsOnly = both
            concernsOnly.skinTypeIds = []
            var result = QuizMatches.failed
            for filters in (saved ? [recommended] : []) + [both, concernsOnly] {
                guard let page = try? await self?.matchProducts(filters.toQuery(page: 1, limit: previewCount, search: nil))
                else {
                    result = .failed
                    break
                }
                result = .ready(products: page.products, total: page.total, filters: filters,
                                relaxed: filters.skinTypeIds.isEmpty)
                if page.total > 0 { break }
            }
            if !Task.isCancelled { self?.state.matches = result }
        }
        // Routines are a bonus under the products: a failure just leaves them out.
        Task { [weak self, routines] in
            let found = try? await routines.list(
                target: RoutineSummary.targetSkin, skinTypeIds: [skinTypeId],
                skinConcernIds: concerns, limit: routinePreviewCount
            )
            self?.state.routines = found ?? []
        }
    }

    public func retake() {
        matchTask?.cancel()
        advanceTask?.cancel()
        drafts.clear()
        state = QuizState(options: state.options)
    }

    private func answer(_ change: (inout QuizAnswers) -> Void) {
        change(&state.answers)
        state.saveFailed = false
        persist()
    }

    private func persist() {
        drafts.write(QuizDraft(state.answers, step: state.step, finished: state.showResults))
    }
}

/// The ingredients to offer: the first `shown` plus whatever is already picked, or the matches
/// for what was typed.
public func visibleIngredients(
    _ all: [FilterOption], query: String, selected: Set<Int>, shown: Int = 16, maxMatches: Int = 40
) -> [FilterOption] {
    let text = query.trimmed
    guard text.isEmpty else {
        return Array(all.filter {
            $0.nameEn.localizedCaseInsensitiveContains(text) || $0.nameAr.contains(text)
        }.prefix(maxMatches))
    }
    var seen = Set<Int>()
    return (all.filter { selected.contains($0.id) } + all.prefix(shown)).filter { seen.insert($0.id).inserted }
}
