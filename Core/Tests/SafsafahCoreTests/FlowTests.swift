import Foundation
import XCTest
@testable import SafsafahCore

private final class FakeSession: SessionStatus {
    var isLoggedIn = true
}

private final class FakeOrders: OrderService {
    var failure: Error?
    var applied: [String] = []

    func placeOrder(_ info: CheckoutInfo, items: [CartItem]) async throws -> Order {
        if let failure { throw failure }
        return Order(id: 7, total: 150, subtotal: 100, shipping: 50, discount: 0, status: "", createdAt: "")
    }

    func applyPromo(_ code: String, items: [CartItem]) async throws -> PromoQuote {
        if let failure { throw failure }
        applied.append(code)
        return PromoQuote(code: code, subtotal: 100, discount: 10)
    }

    func appliedPromo() async throws -> String? { nil }
    func removePromo() async throws {}
    func points() async throws -> PointsInfo? { nil }
}

@MainActor
final class CheckoutFlowTests: XCTestCase {
    private let orders = FakeOrders()
    private let session = FakeSession()
    private let recorded = RecordingSink()
    private var cart: CartStore!
    private var flow: CheckoutFlow!

    private func makeFlow() {
        let defaults = UserDefaults(suiteName: "tests.\(UUID().uuidString)")!
        cart = CartStore(defaults: defaults)
        cart.add(CartItem(productId: "1", productNameAr: "", productNameEn: "", price: 100, qty: 1,
                          imageUrl: "", brandAr: "", brandEn: ""))
        flow = CheckoutFlow(orders: orders, cart: cart, session: session,
                            pendingPromo: PendingPromoStore(defaults: defaults),
                            analytics: Analytics([recorded]))
    }

    func testGuestCodeIsAppliedAfterSigningIn() async {
        makeFlow()
        session.isLoggedIn = false
        await flow.applyPromo(" save ")
        XCTAssertTrue(flow.state.promoNeedsLogin)
        XCTAssertEqual(flow.savedCode, "SAVE")
        XCTAssertEqual(orders.applied, [])

        session.isLoggedIn = true
        await flow.sessionChanged()
        XCTAssertEqual(flow.state.promo?.code, "SAVE")
    }

    func testPlacingAnOrderEmptiesTheCart() async {
        makeFlow()
        await flow.placeOrder(name: "n", address: "a", phone: "01012345678", notes: "")
        XCTAssertEqual(flow.state.placedOrder?.id, 7)
        XCTAssertTrue(cart.items.isEmpty)
        XCTAssertEqual(recorded.names, ["add_payment_info", "purchase"])
    }

    func testAFailedOrderKeepsTheCart() async {
        makeFlow()
        orders.failure = APIError.server(status: 422, message: "sold out")
        await flow.placeOrder(name: "n", address: "a", phone: "01012345678", notes: "")
        XCTAssertEqual(flow.state.error, "sold out")
        XCTAssertEqual(recorded.names, ["add_payment_info"])
        XCTAssertFalse(flow.state.isPlacingOrder)
        XCTAssertEqual(cart.items.count, 1)
    }
}

private final class FakeCollaborators: CollaboratorService {
    var failure: CollaboratorError?
    var sent = 0

    func profile() async throws -> Collaboration { Collaboration(profile: nil, stats: nil) }

    func apply(_ values: [ApplicationField: String]) async throws -> Collaboration {
        sent += 1
        if let failure { throw failure }
        return Collaboration(profile: nil, stats: nil)
    }
}

@MainActor
final class CollaboratorFlowTests: XCTestCase {
    func testMistakesStopBeforeSending() async {
        let service = FakeCollaborators()
        let flow = CollaboratorFlow(service: service)
        await flow.submit()
        XCTAssertNotNil(flow.state.errors[.instagram])
        XCTAssertEqual(service.sent, 0)
    }

    func testTakenCodeIsShownOnItsField() async {
        let service = FakeCollaborators()
        service.failure = .codeTaken
        let flow = CollaboratorFlow(service: service)
        flow.set(.instagram, "https://instagram.com/x")
        await flow.submit()
        XCTAssertNotNil(flow.state.errors[.code])
        XCTAssertFalse(flow.state.isSubmitting)
    }
}
