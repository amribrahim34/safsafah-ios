import Foundation

public enum StockAlertState: Equatable, Sendable {
    case idle, sending, done
    case failed(String)
}

/// "Notify me when available" for one product.
@MainActor
public final class StockAlertFlow {
    public private(set) var state = StockAlertState.idle {
        didSet { onChange?(state) }
    }
    public var onChange: ((StockAlertState) -> Void)?

    private let productId: String
    private let service: StockAlertService
    private let session: SessionStatus

    public init(productId: String, service: StockAlertService, session: SessionStatus) {
        self.productId = productId
        self.service = service
        self.session = session
    }

    public var needsEmail: Bool { !session.isLoggedIn }

    public func submit(email: String = "", mobile: String = "") async {
        guard state != .sending, state != .done else { return }
        let email = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let mobile = mobile.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needsEmail || !email.isEmpty else { return }

        state = .sending
        do {
            try await service.requestStockAlert(
                productId: productId,
                email: email.isEmpty ? nil : email,
                mobile: mobile.isEmpty ? nil : mobile
            )
            state = .done
        } catch {
            state = .failed((error as? APIError ?? .invalidResponse).userMessage)
        }
    }
}
