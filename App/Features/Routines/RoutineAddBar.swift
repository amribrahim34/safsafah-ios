import SafsafahCore
import SwiftUI

/// Adds the whole routine to the cart, or opens the cart when it is all there.
struct RoutineAddBar: View {
    let routine: RoutineDetail
    @Environment(AppRouter.self) private var router
    @Environment(CartModel.self) private var cart

    var body: some View {
        let (buyable, soldOut) = purchasableProducts(routine.steps)
        let allInCart = !buyable.isEmpty && buyable.allSatisfy { cart.qty($0.id) > 0 }
        VStack(alignment: .leading, spacing: 6) {
            if !soldOut.isEmpty {
                Text(L("\(soldOut.count) منتج غير متوفر وسيُترك خارج السلة.",
                       "\(soldOut.count) out-of-stock \(soldOut.count == 1 ? "product" : "products") will be left out."))
                    .font(.cairo(12, .medium)).foregroundStyle(Color.textSecondary)
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(L("الروتين كله", "Whole routine")).font(.cairo(11)).foregroundStyle(Color.textSecondary)
                    Text(formatPrice(routine.total)).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
                }
                PrimaryButton(title: title(buyable.isEmpty, allInCart),
                              icon: Image(systemName: allInCart ? "checkmark" : "cart.fill"),
                              cornerRadius: 14, isEnabled: !buyable.isEmpty) {
                    if allInCart { router.cartOpen = true } else { cart.addRoutine(buyable, soldOut: soldOut.count) }
                }
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .background(Color.white.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private func title(_ nothingToBuy: Bool, _ allInCart: Bool) -> String {
        if nothingToBuy { return L("غير متوفر حاليًا", "Out of stock") }
        return allInCart ? L("الروتين في السلة، عرض السلة", "In your cart, view cart")
                         : L("أضف الروتين كله للسلة", "Add the whole routine")
    }
}
