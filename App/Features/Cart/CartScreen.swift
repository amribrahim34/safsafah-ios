import SafsafahCore
import SwiftUI

/// The cart: the Cart tab, and the drawer opened from a product page.
struct CartScreen: View {
    let onClose: () -> Void
    let onCheckout: () -> Void
    @Environment(CartModel.self) private var cart

    var body: some View {
        VStack(spacing: 0) {
            header
            Color.primaryLight.frame(height: 1)
            if cart.items.isEmpty {
                EmptyCartView()
            } else {
                FreeDeliveryBanner(subtotal: cart.subtotal)
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(cart.items, id: \.productId) { CartItemRow(item: $0) }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                }
                CartSummaryBar(subtotal: cart.subtotal, onCheckout: onCheckout)
            }
        }
        .background(Color.screenBackground)
    }

    private var header: some View {
        HStack {
            Text(L("السلة", "Cart")).font(.cairo(20, .bold)).foregroundStyle(Color.brandPrimary)
            Spacer()
            IconButton(systemName: "xmark", label: L("إغلاق", "Close"), color: .textPrimary, action: onClose)
        }
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .padding(.vertical, 8)
    }
}

private struct EmptyCartView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "cart.fill").font(.system(size: 70))
                .foregroundStyle(Color.brandPrimary.opacity(0.3))
            Text(L("سلتك فارغة حاليًا.", "Your cart is currently empty."))
                .font(.cairo(16)).foregroundStyle(Color.textPrimary.opacity(0.6)).multilineTextAlignment(.center)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
