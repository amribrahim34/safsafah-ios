import Foundation

public struct CollaboratorState: Equatable, Sendable {
    public var collaboration: Collaboration?
    public var isLoading = false
    public var loadError: String?
    public var values: [ApplicationField: String] = [:]
    public var errors: [ApplicationField: String] = [:]
    public var formError: String?
    public var isSubmitting = false
    public var justApplied = false

    public init() {}
}

/// Loading the shopper's collaboration and sending an application.
@MainActor
public final class CollaboratorFlow {
    public private(set) var state = CollaboratorState() {
        didSet { onChange?(state) }
    }
    public var onChange: ((CollaboratorState) -> Void)?

    private let service: CollaboratorService

    public init(service: CollaboratorService) {
        self.service = service
    }

    public func load() async {
        state.isLoading = true
        state.loadError = nil
        do {
            state.collaboration = try await service.profile()
        } catch {
            state.loadError = (error as? APIError ?? .invalidResponse).userMessage
        }
        state.isLoading = false
    }

    public func reset() {
        state = CollaboratorState()
    }

    public func set(_ field: ApplicationField, _ value: String) {
        state.values[field] = value
        state.errors[field] = nil
        state.formError = nil
    }

    public func submit() async {
        guard !state.isSubmitting else { return }
        let problems = validateApplication(state.values)
        guard problems.isEmpty else {
            state.errors = problems
            return
        }
        state.isSubmitting = true
        state.formError = nil
        do {
            state.collaboration = try await service.apply(state.values)
            state.justApplied = true
            state.values = [:]
        } catch CollaboratorError.alreadyApplied {
            await load()
        } catch CollaboratorError.codeTaken {
            state.errors = [.code: L("هذا الكود غير متاح. جرّب كوداً آخر.",
                                     "This code is not available. Please try another one.")]
        } catch {
            state.formError = L("لم نتمكن من إرسال طلبك. حاول مرة أخرى.",
                                "We could not send your application. Please try again.")
        }
        state.isSubmitting = false
    }
}
