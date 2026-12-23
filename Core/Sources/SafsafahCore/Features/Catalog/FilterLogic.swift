import Foundation

public let priceCeiling = 5000

/// One applied filter: its label and the filters left after removing it.
public struct FilterPill: Equatable, Identifiable, Sendable {
    public let label: String
    public let without: CatalogFilters
    public var id: String { label }
}

public func filterPills(_ filters: CatalogFilters, _ options: FilterOptions) -> [FilterPill] {
    let isArabic = AppLanguage.current() == .ar
    func names(_ list: [FilterOption]) -> [Int: String] {
        Dictionary(list.map { ($0.id, $0.name(isArabic)) }, uniquingKeysWith: { _, last in last })
    }
    let categories = Dictionary(options.categories.map { ($0.id, $0.name(isArabic)) }, uniquingKeysWith: { _, b in b })
    let brands = Dictionary(options.brands.map { ($0.id, $0.name(isArabic)) }, uniquingKeysWith: { _, b in b })
    let skinTypes = names(options.skinTypes + options.hairTypes)
    let concerns = names(options.skinConcerns + options.hairConcerns)
    var pills: [FilterPill] = []
    func add(_ label: String, _ change: (inout CatalogFilters) -> Void) {
        var copy = filters
        change(&copy)
        pills.append(FilterPill(label: label, without: copy))
    }
    if filters.onSale { add(L("المخفضة فقط", "Discounted")) { $0.onSale = false } }
    if filters.recommended { add(L("موصى بها", "Recommended")) { $0.recommended = false } }
    for id in filters.categoryIds.sorted() { add(categories[id] ?? "#\(id)") { $0.categoryIds.remove(id) } }
    for id in filters.brandIds.sorted() { add(brands[id] ?? "#\(id)") { $0.brandIds.remove(id) } }
    for id in filters.skinTypeIds.sorted() { add(skinTypes[id] ?? "#\(id)") { $0.skinTypeIds.remove(id) } }
    for id in filters.concernIds.sorted() { add(concerns[id] ?? "#\(id)") { $0.concernIds.remove(id) } }
    if filters.minPrice != nil || filters.maxPrice != nil {
        let from = filters.minPrice.map { formatPrice(Double($0)) }
        let to = filters.maxPrice.map { formatPrice(Double($0)) }
        let label: String
        if let from, let to {
            label = "\(from) - \(to)"
        } else if let from {
            label = L("من \(from)", "From \(from)")
        } else {
            label = L("حتى \(to ?? "")", "Up to \(to ?? "")")
        }
        add(label) {
            $0.minPrice = nil
            $0.maxPrice = nil
        }
    }
    return pills
}

/// Top-level categories with their children; a child is not listed again at the top.
public func categoryTree(_ categories: [Category]) -> [Category] {
    let childIds = Set(categories.flatMap(\.children).map(\.id))
    return categories.filter { !childIds.contains($0.id) }
}

/// What was typed in a price box, Arabic digits included; nil when there is no number.
public func priceInput(_ text: String) -> Int? {
    let digits = text.compactMap(\.wholeNumberValue).filter { $0 < 10 }.prefix(5)
    return digits.isEmpty ? nil : digits.reduce(0) { $0 * 10 + $1 }
}
