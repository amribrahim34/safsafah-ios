import Foundation
import XCTest
@testable import SafsafahCore

private final class FakeSession: SessionStatus {
    var isLoggedIn = false
}

private final class FakeAlerts: StockAlertService {
    var failure: Error?
    var sent: [(productId: String, email: String?, mobile: String?)] = []

    func requestStockAlert(productId: String, email: String?, mobile: String?) async throws {
        if let failure { throw failure }
        sent.append((productId, email, mobile))
    }
}

@MainActor
final class StockAlertFlowTests: XCTestCase {
    private let session = FakeSession()
    private let alerts = FakeAlerts()
    private lazy var flow = StockAlertFlow(productId: "7", service: alerts, session: session)

    func testSignedInShopperNeedsNoDetails() async {
        session.isLoggedIn = true
        await flow.submit()
        XCTAssertEqual(flow.state, .done)
        XCTAssertNil(alerts.sent.first?.email)
    }

    func testGuestSendsTrimmedDetailsAndLeavesOutEmptyOnes() async {
        await flow.submit(email: " A@B.com ", mobile: "  ")
        XCTAssertEqual(flow.state, .done)
        XCTAssertEqual(alerts.sent.first?.email, "a@b.com")
        XCTAssertNil(alerts.sent.first?.mobile)
    }

    func testGuestWithoutEmailSendsNothing() async {
        await flow.submit(email: "  ")
        XCTAssertEqual(flow.state, .idle)
        XCTAssertTrue(alerts.sent.isEmpty)
    }

    func testFailureKeepsTheServerMessage() async {
        alerts.failure = APIError.server(status: 422, message: "bad email")
        await flow.submit(email: "x@y.com")
        XCTAssertEqual(flow.state, .failed("bad email"))
    }
}
