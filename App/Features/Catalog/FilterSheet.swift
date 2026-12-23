import SafsafahCore
import SwiftUI

struct FilterSheet: View {
    let options: FilterOptions
    let isLoggedIn: Bool
    let onApply: (CatalogFilters) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var draft: CatalogFilters
    @State private var brandQuery = ""
    @State private var openCategories: Set<Int>

    init(options: FilterOptions, applied: CatalogFilters, isLoggedIn: Bool, onApply: @escaping (CatalogFilters) -> Void) {
        self.options = options
        self.isLoggedIn = isLoggedIn
        self.onApply = onApply
        _draft = State(initialValue: applied)
        _openCategories = State(initialValue: Set(
            options.categories.filter { $0.children.contains { applied.categoryIds.contains($0.id) } }.map(\.id)
        ))
    }

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L("تصفية المنتجات", "Filter products"))
                    .font(.cairo(20, .bold)).foregroundStyle(Color.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button { dismiss() } label: {
                    Image(systemName: "xmark").foregroundStyle(Color.textSecondary).frame(width: 48, height: 48)
                }
                .accessibilityLabel(L("إغلاق", "Close"))
            }
            .padding(.leading, 20)
            .padding(.trailing, 8)
            .padding(.top, 8)

            ScrollView {
                VStack(spacing: 0) {
                    categoryGroup
                    brandGroup
                    FilterGroup(title: L("السعر", "Price"), count: draft.minPrice != nil || draft.maxPrice != nil ? 1 : 0,
                                startOpen: true) { PriceFields(filters: $draft) }
                    FilterGroup(title: L("العروض", "Offers"), count: [draft.onSale, draft.recommended].filter { $0 }.count,
                                startOpen: true) {
                        CheckRow(label: L("المنتجات المخفضة فقط", "Discounted only"), checked: draft.onSale) {
                            draft.onSale.toggle()
                        }
                        if isLoggedIn {
                            CheckRow(label: L("الموصى بها لبشرتك", "Recommended for your skin"), checked: draft.recommended) {
                                draft.recommended.toggle()
                            }
                        }
                    }
                    chipGroup(L("نوع البشرة", "Skin type"), options.skinTypes, \.skinTypeIds)
                    chipGroup(L("مشاكل البشرة", "Skin concern"), options.skinConcerns, \.concernIds, collapse: true)
                    if !options.hairTypes.isEmpty {
                        chipGroup(L("نوع الشعر", "Hair type"), options.hairTypes, \.skinTypeIds)
                    }
                    if !options.hairConcerns.isEmpty {
                        chipGroup(L("مشاكل الشعر", "Hair concern"), options.hairConcerns, \.concernIds, collapse: true)
                    }
                }
                .padding(.horizontal, 20)
            }

            Color.dividerLine.frame(height: 1)
            GeometryReader { geometry in
                let unit = (geometry.size.width - 12) / 2.6
                HStack(spacing: 12) {
                    Button { draft = CatalogFilters() } label: {
                        Text(L("مسح الكل", "Clear all"))
                            .font(.cairo(14, .medium)).foregroundStyle(Color.brandPrimary)
                            .frame(width: unit, height: 48)
                            .overlay(Capsule().stroke(Color.dividerLine, lineWidth: 1))
                    }
                    .disabled(draft.count == 0)
                    .opacity(draft.count == 0 ? 0.4 : 1)
                    Button {
                        onApply(draft)
                        dismiss()
                    } label: {
                        Text(L("عرض النتائج", "Show results"))
                            .font(.cairo(14, .bold)).foregroundStyle(.white)
                            .frame(width: unit * 1.6, height: 48)
                            .background(Color.brandPrimary, in: Capsule())
                    }
                }
            }
            .frame(height: 48)
            .padding(16)
        }
        .background(Color.surfaceFill)
    }

    private var categoryGroup: some View {
        FilterGroup(title: L("الفئة", "Category"), count: draft.categoryIds.count, startOpen: true) {
            ForEach(categoryTree(options.categories)) { parent in
                HStack {
                    CheckRow(label: parent.name(isArabic), checked: draft.categoryIds.contains(parent.id)) {
                        draft.categoryIds.formSymmetricDifference([parent.id])
                    }
                    if !parent.children.isEmpty {
                        Button { openCategories.formSymmetricDifference([parent.id]) } label: {
                            Image(systemName: openCategories.contains(parent.id) ? "chevron.up" : "chevron.down")
                                .foregroundStyle(Color.brandPrimary).frame(width: 44, height: 44)
                        }
                        .accessibilityLabel(L("الأقسام الفرعية", "Sub-categories"))
                    }
                }
                if openCategories.contains(parent.id) && !parent.children.isEmpty {
                    ChoiceChips(choices: parent.children.map { ($0.id, $0.name(isArabic)) },
                                selected: $draft.categoryIds)
                        .padding(.leading, 40)
                }
            }
        }
    }

    private var brandGroup: some View {
        FilterGroup(title: L("الماركة", "Brand"), count: draft.brandIds.count) {
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.textSecondary)
                TextField(L("ابحث عن ماركة", "Search brands"), text: $brandQuery).font(.cairo(14))
            }
            .padding(.horizontal, 12).frame(height: 48)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.dividerLine, lineWidth: 1))
            .padding(.bottom, 8)
            let query = brandQuery.trimmingCharacters(in: .whitespaces)
            let matches = options.brands.filter {
                query.isEmpty || $0.nameEn.localizedCaseInsensitiveContains(query) || $0.nameAr.contains(query)
            }
            ChoiceChips(choices: matches.map { ($0.id, $0.name(isArabic)) }, selected: $draft.brandIds,
                        collapse: query.isEmpty)
        }
    }

    private func chipGroup(
        _ title: String, _ list: [FilterOption], _ path: WritableKeyPath<CatalogFilters, Set<Int>>, collapse: Bool = false
    ) -> some View {
        let ids = Set(list.map(\.id))
        return FilterGroup(title: title, count: draft[keyPath: path].intersection(ids).count) {
            ChoiceChips(choices: list.map { ($0.id, $0.name(isArabic)) },
                        selected: Binding(get: { draft[keyPath: path] }, set: { draft[keyPath: path] = $0 }),
                        collapse: collapse)
        }
    }
}
