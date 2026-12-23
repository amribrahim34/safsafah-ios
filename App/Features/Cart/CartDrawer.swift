import SwiftUI

/// The cart sliding in from the start edge over a dimmed screen.
struct CartDrawer: View {
    @Environment(AppRouter.self) private var router

    var body: some View {
        ZStack(alignment: .leading) {
            if router.cartOpen {
                Color.black.opacity(0.32).ignoresSafeArea()
                    .onTapGesture { router.cartOpen = false }
                    .transition(.opacity)
                CartScreen(onClose: { router.cartOpen = false }, onCheckout: { router.navigate(.checkout) })
                    .frame(maxWidth: 320)
                    .background(Color.screenBackground.ignoresSafeArea())
                    .transition(.move(edge: .leading))
            }
        }
        .animation(.easeOut(duration: 0.25), value: router.cartOpen)
    }
}
