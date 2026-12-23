import SafsafahCore
import SwiftUI

/// The product of a step, with its own add-to-cart control.
struct RoutineProductRow: View {
    let product: Product
    @Environment(AppRouter.self) private var router
    @Environment(CartModel.self) private var cart

    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        HStack(spacing: 12) {
            RemoteImage(url: product.imageUrl)
                .padding(6)
                .frame(width: 84, height: 84)
                .background(Color.sectionBg, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 0) {
                Text(product.brand(isArabic)).font(.cairo(12, .bold)).foregroundStyle(Color.brandPrimary).lineLimit(1)
                Text(product.name(isArabic)).font(.cairo(14, .bold)).foregroundStyle(Color.textPrimary).lineLimit(2)
                HStack {
                    Text(formatPrice(product.price)).font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
                    Spacer()
                    control
                }
                .padding(.top, 4)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { router.productId = product.id }
    }

    @ViewBuilder private var control: some View {
        if !product.inStock {
            Text(L("غير متوفر", "Out of stock")).font(.cairo(12, .medium)).foregroundStyle(Color.textSecondary)
        } else {
            CartStepperControl(qty: cart.qty(product.id), onChangeQty: { cart.setQty(product.id, $0) },
                               color: .brandPrimary, height: 36) {
                Button { cart.add(product) } label: {
                    Image(systemName: "cart.badge.plus").font(.system(size: 16)).foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 8))
                }
                .accessibilityLabel(L("أضف للسلة", "Add to cart"))
            }
        }
    }
}
