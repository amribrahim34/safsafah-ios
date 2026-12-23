import XCTest
@testable import SafsafahCore

final class RecordingSink: AnalyticsSink {
    var events: [AnalyticsEvent] = []
    var names: [String] { events.map(\.name) }
    func send(_ event: AnalyticsEvent) { events.append(event) }
    func identify(userId: Int) {}
    func reset() {}
}

final class AnalyticsTests: XCTestCase {
    private let item = AnalyticsItem(id: "1", name: "Cleanser", brand: "B", price: 300, quantity: 2)
    private let defaults = UserDefaults(suiteName: "analytics-tests")!

    override func setUp() { defaults.removePersistentDomain(forName: "analytics-tests") }

    func testEcommerceEventsCarryValueAndItems() throws {
        let event = try XCTUnwrap(AnalyticsEvent.purchase(orderId: 7, value: 650, shipping: 50, items: [item]))
        XCTAssertEqual(event.name, "purchase")
        XCTAssertEqual(event.properties["value"], .number(650))
        XCTAssertEqual(event.properties["currency"], .text("EGP"))
        XCTAssertEqual(event.properties["transaction_id"], .text("7"))
        XCTAssertEqual(event.properties["items"], .items([item]))
        XCTAssertEqual(AnalyticsEvent.addToCart([item])?.properties["value"], .number(600))
        XCTAssertNil(AnalyticsEvent.beginCheckout([]))
    }

    func testPostHogRequestKeepsOneAnonymousIdUntilSignIn() throws {
        let client = try XCTUnwrap(PostHogSink(key: "phc_test", host: "https://eu.i.posthog.com", defaults: defaults))
        func body(_ event: AnalyticsEvent) throws -> [String: Any] {
            let request = client.request(for: event)
            XCTAssertEqual(request.url?.absoluteString, "https://eu.i.posthog.com/i/v0/e/")
            return try XCTUnwrap(JSONSerialization.jsonObject(with: try XCTUnwrap(request.httpBody)) as? [String: Any])
        }
        let first = try body(.screen("Home"))
        XCTAssertEqual(first["api_key"] as? String, "phc_test")
        XCTAssertEqual(first["event"] as? String, "$screen")
        XCTAssertEqual((first["properties"] as? [String: Any])?["$screen_name"] as? String, "Home")
        let anonymous = try XCTUnwrap(first["distinct_id"] as? String)
        XCTAssertEqual(try body(.login(method: "email"))["distinct_id"] as? String, anonymous)

        client.identify(userId: 42)
        XCTAssertEqual(try body(.screen("Home"))["distinct_id"] as? String, "42")
        client.reset()
        let afterSignOut = try body(.screen("Home"))["distinct_id"] as? String
        XCTAssertNotEqual(afterSignOut, "42")
        XCTAssertNotEqual(afterSignOut, anonymous)
    }

    func testPostHogIsOffWithoutAKey() {
        XCTAssertNil(PostHogSink(key: "  ", host: nil, defaults: defaults))
    }
}
