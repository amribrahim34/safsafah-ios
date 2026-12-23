import SafsafahCore
import SwiftUI

struct PriceFields: View {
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
