import Foundation
import XCTest
@testable import SafsafahCore

final class ContractTests: XCTestCase {
    private func product(_ json: String) throws -> Product {
        try JSONDecoder().decode(ProductDTO.self, from: Data(json.utf8)).toModel()
    }

    func testFractionalDiscountAndNoStock() throws {
        let p = try product(#"{"id":4,"price":1200,"originalPrice":1200,"finalPrice":1050,"discount":"150.00","discountPercentage":12.5,"inStock":false}"#)
        XCTAssertEqual(p.price, 1050)
        XCTAssertEqual(p.originalPrice, 1200)
        XCTAssertEqual(p.discountPercentage, 13)
        XCTAssertFalse(p.inStock)
    }

    func testHairSplit() throws {
        let hair = try product(#"{"id":9,"productType":"hair","skinTypes":[],"hairTypes":[{"id":31,"nameEn":"Curly hair"}],"hairConcerns":[{"id":41,"nameAr":"تساقط الشعر"}]}"#)
        XCTAssertEqual(hair.skinType(false), "")
        XCTAssertEqual(hair.hairType(false), "Curly hair")
        XCTAssertEqual(hair.hairConcern(true), "تساقط الشعر")
        let old = try product(#"{"id":5,"skinTypes":[{"id":1,"nameEn":"Oily"}]}"#)
        XCTAssertNil(old.productType)
        XCTAssertEqual(old.hairType(false), "")
    }

    func testFilterRoutes() async throws {
        Stub.status = 200
        Stub.routes = [:]
        Stub.body = #"{"data":[]}"#
        Stub.log = []
        let api = APIClient(session: Stub.session())
        _ = try await api.skinConcerns(target: "skin")
        XCTAssertEqual(Stub.last?.url?.query, "target=skin")
        _ = try await api.hairTypes()
        _ = try await api.hairConcerns()
        XCTAssertEqual(Stub.log, ["GET filters/skin-concerns", "GET filters/hair-types", "GET filters/hair-concerns"])
    }
}
