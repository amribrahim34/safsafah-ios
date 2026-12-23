import XCTest
@testable import SafsafahCore

/// The fake server must answer every call the UI tests reach with data the app can read.
final class FakeServerTests: XCTestCase {
    private let defaults = UserDefaults(suiteName: "fake-server-tests")!
    private var session: SessionManager!
    private var api: APIClient!
    private var products: ProductRepository!

    override func setUp() {
        defaults.removePersistentDomain(forName: "fake-server-tests")
        session = SessionManager(defaults: defaults)
        api = session.client(session: FakeServer.session())
        products = ProductRepository(api: api, favorites: FavoriteStore(defaults: defaults), session: session)
    }

    func testCatalogAnswersAreReadable() async throws {
        let page = try await products.products(ProductQuery())
        XCTAssertEqual(page.products.map(\.nameEn), ["Test Cleanser", "Test Serum"])
        let details = try await products.details(id: "2")
        XCTAssertEqual(details.nameEn, "Test Serum")
        XCTAssertFalse(details.descriptionAr.isEmpty)
        let arrivals = try await products.newArrivals()
        XCTAssertEqual(arrivals.count, 2)
        let options = try await products.filterOptions()
        XCTAssertEqual(options.skinTypes.first?.nameEn, "Dry Skin")
        XCTAssertEqual(options.skinConcerns.first?.id, 1)
        _ = try await products.homeSections()
        _ = try await products.bestSellers()
        _ = try await products.homeCategories()
        _ = try await products.homeBrands()
        _ = try await products.settings()
    }

    func testRoutineAnswersAreReadable() async throws {
        let routines = RoutineRepository(api: api)
        let list = try await routines.list()
        XCTAssertEqual(list.map(\.nameEn), ["Test Routine"])
        let detail = try await routines.details(slug: list[0].slugEn)
        XCTAssertEqual(detail.steps.count, 2)
    }

    func testGuestAndSignedInOrders() async throws {
        let orders = OrderRepository(api: api, session: session)
        let items = [CartItem(try await products.details(id: "1"))]
        let info = CheckoutInfo(name: "A", mobile: "01000000000", address: "B")
        let guest = try await orders.placeOrder(info, items: items)
        XCTAssertEqual(guest.id, 4242)

        try await AuthRepository(api: api, session: session).login(identifier: "a@b.com", password: "secret")
        XCTAssertEqual(session.state.user?.name, "Test Shopper")
        let member = try await orders.placeOrder(info, items: items)
        XCTAssertEqual(member.id, 4242)
        _ = try await orders.points()
        let promo = try await orders.appliedPromo()
        XCTAssertNil(promo)
        await products.syncWishlist()
    }

    func testUnknownCallsFailInsteadOfReachingTheNetwork() async {
        do {
            let _: MessageResponse = try await api.get("no-such-endpoint")
            XCTFail("expected a 404")
        } catch {
            XCTAssertEqual(error as? APIError, .server(status: 404, message: "Not faked"))
        }
    }
}
