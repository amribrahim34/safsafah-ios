import Foundation

// What the feature flows need from the server. Flows depend on these, not on the repositories,
// so tests can hand them a fake.

public protocol OrderService {
    func placeOrder(_ info: CheckoutInfo, items: [CartItem]) async throws -> Order
    func applyPromo(_ code: String, items: [CartItem]) async throws -> PromoQuote
    func appliedPromo() async throws -> String?
    func removePromo() async throws
    func points() async throws -> PointsInfo?
}

public protocol CollaboratorService {
    func profile() async throws -> Collaboration
    func apply(_ values: [ApplicationField: String]) async throws -> Collaboration
}

public protocol SessionStatus: AnyObject {
    var isLoggedIn: Bool { get }
}

extension OrderRepository: OrderService {}
extension CollaboratorRepository: CollaboratorService {}
extension SessionManager: SessionStatus {}
