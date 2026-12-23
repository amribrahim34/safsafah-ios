import XCTest
@testable import SafsafahCore

final class FilterLogicTests: XCTestCase {
    func testPillsRemoveOneFilter() {
        AppLanguage.current = { .en }
        defer { AppLanguage.current = { .ar } }
        var options = FilterOptions()
        options.brands = [Brand(id: 7, nameAr: "أ", nameEn: "Anua", logoUrl: "")]
        let pills = filterPills(CatalogFilters(brandIds: [7], concernIds: [3], onSale: true), options)
        XCTAssertEqual(pills.map(\.label), ["Discounted", "Anua", "#3"])
        XCTAssertEqual(pills[1].without, CatalogFilters(concernIds: [3], onSale: true))
    }

    func testTreeAndPriceInput() {
        let child = SafsafahCore.Category(id: 2, nameAr: "", nameEn: "", imageUrl: "")
        let parent = SafsafahCore.Category(id: 1, nameAr: "", nameEn: "", imageUrl: "", children: [child])
        XCTAssertEqual(categoryTree([parent, child]).map(\.id), [1])
        XCTAssertEqual(priceInput("١٢0a"), 120)
        XCTAssertNil(priceInput(""))
    }
}
