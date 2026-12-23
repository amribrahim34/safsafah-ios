import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif
import XCTest
@testable import SafsafahCore

/// Every request here goes to `Stub`; nothing reaches production.
final class APITests: XCTestCase {
    private let client = APIClient(session: Stub.session())

    private func stub(_ body: String) {
        Stub.status = 200
        Stub.body = body
    }

    private func fixture(_ name: String) throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        stub(try String(contentsOf: root.appendingPathComponent("Fixtures/\(name).json"), encoding: .utf8))
    }

    private var lastLine: String {
        "\(Stub.last?.httpMethod ?? "") \(Stub.last?.url?.absoluteString.replacingOccurrences(of: APIClient.baseURL.absoluteString, with: "") ?? "")"
    }

    func testProducts() async throws {
        try fixture("products")
        let products = try await client.products().data.map { $0.toModel() }
        let first = try XCTUnwrap(products.first)
        XCTAssertEqual(first.id, "646")
        XCTAssertGreaterThan(first.price, 0)
        XCTAssertFalse(first.media.isEmpty)
        XCTAssertFalse(first.descriptionEn.contains("<"))
        XCTAssertFalse(first.descriptionEn.contains("&nbsp;"))
    }

    func testProductAndHome() async throws {
        try fixture("product")
        let product = try await client.productDetails(id: "646").data.toModel()
        XCTAssertEqual(product.id, "646")
        try fixture("home-sections")
        let section = try await client.homeSections().data[0].toModel()
        XCTAssertEqual(section.key, "winterMoisturizers")
        XCTAssertEqual(section.filters.categoryIds, [33])
        XCTAssertFalse(section.products.isEmpty)
        try fixture("home-brands")
        let brands = try await client.homeBrands().data
        XCTAssertEqual(brands[0].toModel().nameEn, "Balea")
        try fixture("home-categories")
        let categories = try await client.homeCategories().data
        XCTAssertEqual(categories[0].toModel().nameEn, "Skin Care")
    }

    func testFiltersAndSettings() async throws {
        try fixture("filters-categories")
        let categories = try await client.categories().data
        XCTAssertFalse(categories[0].toModel().children.isEmpty)
        try fixture("filters-skin-types")
        let types = try await client.skinTypes(target: "skin").data
        XCTAssertEqual(types[0].toModel().nameEn, "Dry Skin")
        XCTAssertEqual(lastLine, "GET filters/skin-types?target=skin")
        try fixture("filters-skin-concerns")
        let concerns = try await client.skinConcerns().data
        XCTAssertEqual(concerns[0].toModel().nameAr, "حب الشباب")
        try fixture("filters-active-ingredients")
        let ingredients = try await client.activeIngredients().data
        XCTAssertEqual(ingredients[0].toModel().nameEn, "Hyaluronic Acid")
        try fixture("settings")
        let settings = try await client.settings().data.toModel()
        XCTAssertEqual(settings.mobile, "201061016045")
        XCTAssertNil(settings.whatsApp)
    }

    func testRoutines() async throws {
        try fixture("routines")
        let list = try await client.routines().data.map { $0.toSummary() }
        XCTAssertEqual(list.first?.slugEn, "calm-acne-oily-sensitive")
        try fixture("routine")
        let detail = try await client.routine(slug: "روتين/x").data.toDetail()
        XCTAssertTrue(lastLine.hasSuffix("%2Fx"))
        XCTAssertEqual(detail.summary.stepsCount, detail.steps.count)
        XCTAssertFalse(detail.steps.isEmpty)
        XCTAssertGreaterThan(detail.total, 0)
        // Only Arabic intro in the fixture: English falls back to it.
        XCTAssertEqual(detail.summary.intro(false), detail.summary.intro(true))
    }

    func testProductQuery() async throws {
        stub(#"{"data":[]}"#)
        _ = try await client.products(searchQuery: "a+b & c", brandIds: [1, 2], sale: 1)
        XCTAssertEqual(lastLine, "GET products?page=1&limit=12&searchQuery=a%2Bb%20%26%20c&brandIds%5B%5D=1&brandIds%5B%5D=2&sale=1")
    }

    func testMinimalAndStringNumbers() throws {
        let decoder = JSONDecoder()
        let bare = try decoder.decode(ProductDTO.self, from: Data(#"{"id":1}"#.utf8)).toModel()
        XCTAssertEqual(bare, Product(id: "1"))
        let json = #"{"id":1,"price":"100.00","finalPrice":"80","originalPrice":100,"image":"i","video_url":"https://youtu.be/x"}"#
        let product = try decoder.decode(ProductDTO.self, from: Data(json.utf8)).toModel()
        XCTAssertEqual(product.price, 80)
        XCTAssertTrue(product.hasDiscount)
        XCTAssertEqual(product.gallery().map(\.type), ["image", "youtube"])
    }

    func testRequestBodies() throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        func json<T: Encodable>(_ value: T) throws -> String { String(decoding: try encoder.encode(value), as: UTF8.self) }
        XCTAssertEqual(
            try json(GuestOrderRequestDTO(customerName: "n", customerMobile: "m", customerAddress: "a",
                                          items: [OrderItemRequestDTO(productId: 5, quantity: 2)])),
            #"{"customerAddress":"a","customerMobile":"m","customerName":"n","items":[{"product_id":5,"quantity":2}],"paymentType":"CASH_ON_DELIVERY"}"#
        )
        XCTAssertEqual(try json(LoginRequestDTO(mobile: "0100", password: "p")), #"{"mobile":"0100","password":"p"}"#)
        XCTAssertEqual(
            try json(StoreBeautyProfileDTO(skinTypeId: 1)),
            #"{"avoidedIngredientIds":[],"preferredIngredientIds":[],"skinConcernIds":[],"skinTypeId":1}"#
        )
    }

    func testPointsAndOrder() async throws {
        stub(#"{"data":{"balance":100,"pointValue":"0.10","minPointsToRedeem":10}}"#)
        let points = try await client.points().data.toModel()
        XCTAssertEqual(points.redeemableFor(5), 50)
        XCTAssertEqual(points.redeemableFor(0.5), 0)
        stub(#"{"data":[{"id":7,"total":"150.50","items":[{"id":1,"quantity":2,"product":{"id":3,"nameEn":"x"}}]}]}"#)
        let order = try await client.orders().data[0].toModel()
        XCTAssertEqual(order.total, 150.5)
        XCTAssertEqual(order.lines.first?.productNameEn, "x")
        XCTAssertEqual(lastLine, "GET orders/paginated")
    }
}
