import Foundation
import XCTest
@testable import SafsafahCore

final class ProductRepositoryTests: XCTestCase {
    private var favorites: FavoriteStore!
    private var session: SessionManager!
    private var repository: ProductRepository!

    override func setUp() {
        let name = "tests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: name)!
        favorites = FavoriteStore(defaults: defaults)
        session = SessionManager(defaults: defaults)
        repository = ProductRepository(api: session.client(session: Stub.session()), favorites: favorites, session: session)
        Stub.status = 200
        Stub.log = []
        Stub.routes = [:]
        Stub.body = #"{"data":[]}"#
    }

    func testBlankSearchAndFlags() async throws {
        var query = ProductQuery()
        query.searchQuery = "  "
        query.recommended = true
        let page = try await repository.products(query)
        XCTAssertEqual(Stub.last?.url?.query, "page=1&limit=12&recommended=1")
        XCTAssertFalse(page.hasNextPage)
    }

    func testGuestFavoritesStayOnThePhone() async {
        await repository.toggleFavorite(Product(id: "4"))
        XCTAssertTrue(favorites.contains("4"))
        await repository.syncWishlist()
        XCTAssertTrue(Stub.log.isEmpty)
    }

    func testSignedInFavoritesReachTheWishlist() async {
        session.save(token: "t", user: AuthUser(id: 1, name: "", email: "", mobile: ""))
        Stub.routes = ["GET wishlist": #"{"data":[{"id":9,"nameEn":"x"}]}"#,
                       "POST wishlist/4": "{}", "DELETE wishlist/4": "{}"]
        await repository.toggleFavorite(Product(id: "4"))
        await repository.toggleFavorite(Product(id: "4"))
        XCTAssertEqual(Stub.log, ["POST wishlist/4", "DELETE wishlist/4"])
        await repository.syncWishlist()
        XCTAssertEqual(favorites.items.map(\.productId), ["9"])
        XCTAssertTrue(favorites.items[0].toProduct().isInWishlist)
    }
}
