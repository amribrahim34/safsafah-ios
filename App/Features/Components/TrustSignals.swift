import SafsafahCore
import SwiftUI

private struct Trust: Identifiable {
    let icon, title, description: String
    var id: String { icon }
}

// The website's copy. 3-7 days is its delivery promise.
private func trustItems() -> [Trust] {
    [
        Trust(icon: "ic_check_circle",
              title: L("من الوكيل المعتمد في مصر فقط", "Official Egyptian distributors only"),
              description: L("نشتري كل ماركة من الوكيل الذي يعلنه موقعها الرسمي لمصر.",
                             "We buy each brand from the distributor it lists for Egypt.")),
        Trust(icon: "ic_cash",
              title: L("الدفع عند الاستلام", "Cash on delivery"),
              description: L("ادفعي نقدًا للمندوب عند وصول طلبكِ.", "Pay the courier in cash when your order arrives.")),
        Trust(icon: "ic_return",
              title: L("إرجاع خلال 14 يومًا", "14-day returns"),
              description: L("للمنتجات غير المفتوحة في عبوتها الأصلية المختومة.", "For unopened products in sealed packaging.")),
        Trust(icon: "ic_truck",
              title: L("توصيل لكل أنحاء مصر", "Delivery across Egypt"),
              description: L("يصلكِ خلال 3 إلى 7 أيام.", "Arrives in 3 to 7 days.")),
    ]
}

/// 2x2 reassurance cards.
struct TrustStrip: View {
    var body: some View {
        let items = trustItems()
        Grid(horizontalSpacing: 10, verticalSpacing: 10) {
            ForEach([0, 2], id: \.self) { start in
                GridRow {
                    card(items[start], first: start == 0)
                    card(items[start + 1], first: false)
                }
            }
        }
    }

    private func card(_ item: Trust, first: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(item.icon).renderingMode(.template).resizable().scaledToFit()
                .frame(width: 20, height: 20).foregroundStyle(Color.brandPrimary)
            Text(item.title).font(.cairo(14, .bold)).foregroundStyle(Color.textPrimary).padding(.top, 6)
            Text(item.description).font(.cairo(11, .medium)).foregroundStyle(Color.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(12)
        .background(first ? Color.primaryLight : .white, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(first ? Color.brandPrimary.opacity(0.25) : .dividerLine, lineWidth: 1))
        .shadow(color: .black.opacity(0.05), radius: 1, y: 1)
    }
}

/// The compact list shown on the product page.
struct TrustList: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(trustItems().prefix(3)) { item in
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill").foregroundStyle(Color.brandPrimary)
                    Text(item.title).font(.cairo(12, .semiBold)).foregroundStyle(Color.textPrimary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.dividerLine, lineWidth: 1))
    }
}
