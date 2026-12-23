import Observation
import SafsafahCore

@Observable
final class RoutineModel {
    enum Detail: Equatable {
        case loading, failed, notFound
        case ready(RoutineDetail)
    }

    private(set) var target: String?
    private(set) var routines: [RoutineSummary] = []
    private(set) var isLoading = true
    private(set) var failed = false
    private(set) var detail = Detail.loading

    private let repository: RoutineRepository
    private var loaded = false
    private var listTask: Task<Void, Never>?
    private var detailTask: Task<Void, Never>?

    init(repository: RoutineRepository) {
        self.repository = repository
    }

    func loadList(target: String?, force: Bool = false) {
        guard force || !loaded || target != self.target || failed else { return }
        loaded = true
        listTask?.cancel()
        self.target = target
        isLoading = true
        failed = false
        listTask = Task { @MainActor in
            do {
                let list = try await repository.list(target: target)
                guard !Task.isCancelled else { return }
                routines = list
            } catch {
                guard !Task.isCancelled else { return }
                failed = true
            }
            isLoading = false
        }
    }

    func openDetail(_ slug: String) {
        // Coming back from a product page keeps what is already on screen.
        if case .ready(let routine) = detail,
           routine.summary.slug(AppLanguage.current() == .ar) == slug { return }
        detailTask?.cancel()
        detail = .loading
        detailTask = Task { @MainActor in
            let result: Detail
            do {
                result = .ready(try await repository.details(slug: slug))
            } catch APIError.server(404, _) {
                result = .notFound
            } catch {
                result = .failed
            }
            if !Task.isCancelled { detail = result }
        }
    }
}
