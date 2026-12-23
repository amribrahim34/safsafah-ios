import SafsafahCore
import SwiftUI

private let collapsedChoices = 12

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

private struct FilterGroup<Content: View>: View {
    let title: String
    let count: Int
    var startOpen = false
    @ViewBuilder let content: Content
    @State private var open: Bool?

    var body: some View {
        let isOpen = open ?? (startOpen || count > 0)
        VStack(alignment: .leading, spacing: 0) {
            Button { open = !isOpen } label: {
                HStack(spacing: 8) {
                    Text(title).font(.cairo(16, .bold)).foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if count > 0 {
                        Text(verbatim: "\(count)").font(.cairo(11, .bold)).foregroundStyle(.white)
                            .frame(minWidth: 16, minHeight: 16).padding(.horizontal, 4)
                            .background(Color.brandPrimary, in: Capsule())
                    }
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").foregroundStyle(Color.textSecondary)
                }
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if isOpen {
                VStack(alignment: .leading, spacing: 0) { content }.padding(.bottom, 8)
            }
            Color.dividerLine.frame(height: 1)
        }
    }
}

private struct CheckRow: View {
    let label: String
    let checked: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: checked ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20))
                    .foregroundStyle(checked ? Color.brandPrimary : Color.textSecondary)
                Text(label).font(.cairo(14)).foregroundStyle(Color.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(checked ? .isSelected : [])
    }
}

private struct ChoiceChips: View {
    let choices: [(Int, String)]
    @Binding var selected: Set<Int>
    var collapse = false
    @State private var expanded = false

    var body: some View {
        // Collapsed, the chosen ones come first so they stay visible.
        let short = collapse && !expanded && choices.count > collapsedChoices
        let shown = short
            ? Array((choices.filter { selected.contains($0.0) } + choices.filter { !selected.contains($0.0) })
                .prefix(collapsedChoices))
            : choices
        VStack(alignment: .leading, spacing: 4) {
            FlowLayout {
                ForEach(shown, id: \.0) { id, label in
                    let on = selected.contains(id)
                    Button { selected.formSymmetricDifference([id]) } label: {
                        HStack(spacing: 6) {
                            if on { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
                            Text(label).font(.cairo(14, .medium))
                        }
                        .foregroundStyle(on ? Color.white : Color.textPrimary)
                        .padding(.horizontal, 12).frame(minHeight: 32)
                        .background(on ? Color.brandPrimary : Color.clear, in: RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(on ? Color.clear : Color.dividerLine, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
            if collapse && choices.count > collapsedChoices {
                Button(expanded ? L("عرض أقل", "Show less")
                                : L("عرض الكل (\(choices.count))", "Show all (\(choices.count))")) {
                    expanded.toggle()
                }
                .font(.cairo(14, .medium))
            }
        }
    }
}

private struct PriceFields: View {
    @Binding var filters: CatalogFilters

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                field(L("من (ج.م)", "Min (EGP)"), \.minPrice)
                field(L("إلى (ج.م)", "Max (EGP)"), \.maxPrice)
            }
            RangeSlider(filters: $filters)
        }
    }

    private func field(_ label: String, _ path: WritableKeyPath<CatalogFilters, Int?>) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.cairo(11)).foregroundStyle(Color.textSecondary)
            TextField("", text: Binding(
                get: { filters[keyPath: path].map(String.init) ?? "" },
                set: { filters[keyPath: path] = priceInput($0) }
            ))
            .keyboardType(.numberPad)
            .font(.cairo(16))
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.dividerLine, lineWidth: 1))
    }
}

/// Two thumbs over 0...priceCeiling. An end left at its limit means "no limit".
private struct RangeSlider: View {
    @Binding var filters: CatalogFilters
    private let thumb: CGFloat = 20

    var body: some View {
        let low = min(max(filters.minPrice ?? 0, 0), priceCeiling)
        let high = min(max(filters.maxPrice ?? priceCeiling, low), priceCeiling)
        GeometryReader { geometry in
            let width = geometry.size.width - thumb
            let middle = geometry.size.height / 2
            ZStack {
                Capsule().fill(Color.primaryLight).frame(height: 4)
                Capsule().fill(Color.brandPrimary)
                    .frame(width: abs(x(high, width) - x(low, width)), height: 4)
                    .position(x: (x(low, width) + x(high, width)) / 2, y: middle)
                handle.position(x: x(low, width), y: middle)
                handle.position(x: x(high, width), y: middle)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                let picked = value(drag.location.x, width)
                let start = value(drag.startLocation.x, width)
                if abs(start - low) < abs(start - high) {
                    let new = min(picked, high)
                    filters.minPrice = new > 0 ? new : nil
                } else {
                    let new = max(picked, low)
                    filters.maxPrice = new < priceCeiling ? new : nil
                }
            })
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(height: 32)
    }

    // Laid out left to right and mirrored by hand, so drag positions need no guessing.
    private var mirrored: Bool { AppLanguage.current() == .ar }

    private func x(_ value: Int, _ width: CGFloat) -> CGFloat {
        let fraction = CGFloat(value) / CGFloat(priceCeiling)
        return thumb / 2 + (mirrored ? 1 - fraction : fraction) * width
    }

    private func value(_ x: CGFloat, _ width: CGFloat) -> Int {
        let fraction = min(max((x - thumb / 2) / width, 0), 1)
        return Int((mirrored ? 1 - fraction : fraction) * CGFloat(priceCeiling))
    }

    private var handle: some View {
        Circle().fill(Color.brandPrimary).frame(width: thumb, height: thumb)
    }
}
