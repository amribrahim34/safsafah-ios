import SafsafahCore
import SwiftUI

/// One line of the cart: picture, name, price, quantity and remove.
struct CartItemRow: View {
    let item: CartItem
    @Environment(CartModel.self) private var cart

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        HStack(spacing: 0) {
            RemoteImage(url: item.imageUrl)
                .frame(width: 60, height: 60)
                .background(Color.primaryLight)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 0) {
                Text(item.brand(isArabic)).font(.cairo(11, .semiBold)).foregroundStyle(Color.brandAccent)
                Text(item.productName(isArabic)).font(.cairo(14, .bold)).foregroundStyle(Color.textPrimary).lineLimit(2)
                Text(formatPrice(item.price)).font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary).padding(.top, 6)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.leading, 12)
            .padding(.trailing, 8)
            controls
        }
        .padding(8)
        .background(Color.surfaceFill, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
    }

    private var controls: some View {
        VStack(alignment: .trailing, spacing: 12) {
            Button { cart.remove(item.productId) } label: {
                Image(systemName: "trash.fill").font(.system(size: 16)).foregroundStyle(Color.errorRed)
                    .frame(width: 24, height: 24)
            }
            .accessibilityLabel(L("حذف", "Remove"))
            HStack(spacing: 4) {
                quantityButton("minus", L("إنقاص", "Decrease")) { cart.setQty(item.productId, item.qty - 1) }
                Text(verbatim: "\(item.qty)").font(.cairo(14, .bold)).padding(.horizontal, 4)
                quantityButton("plus", L("زيادة", "Increase")) { cart.setQty(item.productId, item.qty + 1) }
            }
        }
    }

    private func quantityButton(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.brandPrimary)
                .frame(width: 32, height: 32)
                .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 8))
        }
        .accessibilityLabel(label)
    }
}
