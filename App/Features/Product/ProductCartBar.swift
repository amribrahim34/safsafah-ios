import SafsafahCore
import SwiftUI

/// The bar at the bottom of the product page: add, or adjust and view the cart.
struct ProductCartBar: View {
    let product: Product
    @Environment(AppRouter.self) private var router
    @Environment(CartModel.self) private var cart

    var body: some View {
        let qty = cart.qty(product.id)
        return HStack(spacing: 12) {
            if qty > 0 {
                // In the cart: quantity stepper + "View cart", kept in sync with the cart.
                CartStepperControl(qty: qty, onChangeQty: { cart.setQty(product.id, $0) }, color: .brandPrimary, height: 50) {
                    EmptyView()
                }
                Button { router.cartOpen = true } label: {
                    barButton("checkmark.circle.fill", L("في السلة · عرض السلة", "In cart · View cart"),
                              .cartTeal)
                }
            } else {
                Button { cart.add(product) } label: {
                    barButton("cart.fill",
                              product.inStock ? L("أضيفي للسلة", "Add to Cart") : L("غير متوفر حالياً", "Out of stock"),
                              product.inStock ? .brandPrimary : Color.textPrimary.opacity(0.12))
                }
                .disabled(!product.inStock)
            }
        }
        .buttonStyle(.plain)
        .padding(16)
        .background(Color.surfaceFill.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private func barButton(_ icon: String, _ text: String, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
            Text(text).font(.cairo(15, .bold)).lineLimit(1)
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity)
        .frame(height: 50)
        .background(color, in: RoundedRectangle(cornerRadius: 8))
    }
}
