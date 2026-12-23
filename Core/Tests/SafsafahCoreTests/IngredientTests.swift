import XCTest
@testable import SafsafahCore

final class IngredientTests: XCTestCase {
    private let all = (1...30).map { FilterOption(id: $0, nameAr: "مكون \($0)", nameEn: "Ingredient \($0)") }

    func testPickedOnesStayVisibleAndAppearOnce() {
        let visible = visibleIngredients(all, query: " ", selected: [2, 30], shown: 3)
        XCTAssertEqual(visible.map(\.id), [2, 30, 1, 3])
    }

    func testSearchIgnoresCase() {
        XCTAssertEqual(visibleIngredients(all, query: "INGREDIENT 30", selected: []).map(\.id), [30])
    }
}
