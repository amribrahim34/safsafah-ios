import Observation
import SafsafahCore

@Observable
final class CollaboratorModel {
    private(set) var collaboration: Collaboration?
    private(set) var isLoading = false
    private(set) var loadError: String?
    private(set) var values: [ApplicationField: String] = [:]
    private(set) var errors: [ApplicationField: String] = [:]
    private(set) var formError: String?
    private(set) var isSubmitting = false
    private(set) var justApplied = false

    private let repository: CollaboratorRepository

    init(repository: CollaboratorRepository) {
        self.repository = repository
    }

    @MainActor
    func load() async {
        isLoading = true
        loadError = nil
        do {
            collaboration = try await repository.profile()
        } catch {
            loadError = userMessage(error)
        }
        isLoading = false
    }

    func reset() {
        collaboration = nil
        loadError = nil
        values = [:]
        errors = [:]
        formError = nil
        justApplied = false
    }

    func set(_ field: ApplicationField, _ value: String) {
        values[field] = value
        errors[field] = nil
        formError = nil
    }

    func submit() {
        guard !isSubmitting else { return }
        let problems = validateApplication(values)
        guard problems.isEmpty else {
            errors = problems
            return
        }
        isSubmitting = true
        formError = nil
        Task { @MainActor in
            do {
                collaboration = try await repository.apply(values)
                justApplied = true
                values = [:]
            } catch CollaboratorError.alreadyApplied {
                await load()
            } catch CollaboratorError.codeTaken {
                errors = [.code: L("هذا الكود غير متاح. جرّب كوداً آخر.",
                                   "This code is not available. Please try another one.")]
            } catch {
                formError = L("لم نتمكن من إرسال طلبك. حاول مرة أخرى.",
                              "We could not send your application. Please try again.")
            }
            isSubmitting = false
        }
    }
}
