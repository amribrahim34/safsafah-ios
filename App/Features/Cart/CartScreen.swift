import SafsafahCore
import SwiftUI

/// The cart: the Cart tab, and the drawer opened from a product page.
struct CartScreen: View {
    let onClose: () -> Void
    let onCheckout: () -> Void
    @Environment(AppModel.self) private var app

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(L("السلة", "Cart")).font(.cairo(20, .bold)).foregroundStyle(Color.brandPrimary)
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark").foregroundStyle(Color.textPrimary).frame(width: 48, height: 48)
                }
                .accessibilityLabel(L("إغلاق", "Close"))
            }
            .padding(.leading, 16)
            .padding(.trailing, 4)
            .padding(.vertical, 8)
            Color.primaryLight.frame(height: 1)

            if app.cartItems.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "cart.fill").font(.system(size: 70))
                        .foregroundStyle(Color.brandPrimary.opacity(0.3))
                    Text(L("سلتك فارغة حاليًا.", "Your cart is currently empty."))
                        .font(.cairo(16)).foregroundStyle(Color.textPrimary.opacity(0.6)).multilineTextAlignment(.center)
                }
                .padding(24)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                filled
            }
        }
        .background(Color.screenBackground)
    }

    private var filled: some View {
        let subtotal = app.cartItems.reduce(0) { $0 + $1.totalCost() }
        let free = subtotal > 2000
        let fee = deliveryFee(for: subtotal)
        return VStack(spacing: 0) {
            VStack(spacing: 6) {
                Text(free ? L("مبروك! حصلتِ على توصيل مجاني 🎉", "Congrats! You got Free Delivery 🎉")
                          : L("أضيفي \(formatPrice(2001 - subtotal)) أخرى للحصول على توصيل مجاني!",
                              "Add \(formatPrice(2001 - subtotal)) more for FREE Delivery!"))
                    .font(.cairo(14, .medium)).foregroundStyle(Color.brandPrimary).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
                if !free {
                    ProgressView(value: min(max(subtotal / 2001, 0), 1))
                        .tint(.brandAccent)
                        .background(Color.white)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.primaryLight)

            ScrollView {
                LazyVStack(spacing: 8) {
                    ForEach(app.cartItems, id: \.productId) { row($0) }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
            }

            Color.primaryLight.frame(height: 1)
            VStack(spacing: 0) {
                Text("\(L("المجموع الفرعي", "Subtotal")) \(formatPrice(subtotal))  ·  \(L("رسوم التوصيل", "Delivery Fee")) \(free ? L("مجاني", "Free") : formatPrice(fee))")
                    .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack {
                    Text(L("الإجمالي", "Total"))
                    Spacer()
                    Text(formatPrice(subtotal + fee))
                }
                .font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary)
                .padding(.vertical, 4)
                Button(action: onCheckout) {
                    Text(L("إتمام الشراء (الدفع عند الاستلام)", "Checkout (Cash on Delivery)"))
                        .font(.cairo(15, .bold)).foregroundStyle(.white)
                        .frame(maxWidth: .infinity).frame(height: 44)
                        .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }

    private func row(_ item: CartItem) -> some View {
        HStack(spacing: 0) {
            AsyncImage(url: URL(string: item.imageUrl)) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                Color.clear
            }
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
            VStack(alignment: .trailing, spacing: 12) {
                Button { app.cart.remove(productId: item.productId) } label: {
                    Image(systemName: "trash.fill").font(.system(size: 16)).foregroundStyle(Color.errorRed)
                        .frame(width: 24, height: 24)
                }
                .accessibilityLabel(L("حذف", "Remove"))
                HStack(spacing: 4) {
                    quantity("minus", L("إنقاص", "Decrease")) { app.cart.setQty(productId: item.productId, item.qty - 1) }
                    Text(verbatim: "\(item.qty)").font(.cairo(14, .bold)).padding(.horizontal, 4)
                    quantity("plus", L("زيادة", "Increase")) { app.cart.setQty(productId: item.productId, item.qty + 1) }
                }
            }
        }
        .padding(8)
        .background(Color.surfaceFill, in: RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.12), radius: 2, y: 1)
    }

    private func quantity(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.brandPrimary)
                .frame(width: 32, height: 32)
                .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 8))
        }
        .accessibilityLabel(label)
    }
}

/// Slides in from the start edge over a dimmed screen.
struct CartDrawer: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        ZStack(alignment: .leading) {
            if app.cartOpen {
                Color.black.opacity(0.32).ignoresSafeArea()
                    .onTapGesture { app.cartOpen = false }
                    .transition(.opacity)
                CartScreen(onClose: { app.cartOpen = false }, onCheckout: { app.navigate(.checkout) })
                    .frame(maxWidth: 320)
                    .background(Color.screenBackground.ignoresSafeArea())
                    .transition(.move(edge: .leading))
            }
        }
        .animation(.easeOut(duration: 0.25), value: app.cartOpen)
    }
}
