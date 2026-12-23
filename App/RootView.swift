import SafsafahCore
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        // Checkout has its own back row and no bars.
        let showChrome = app.screen != .checkout && app.productId == nil
        VStack(spacing: 0) {
            if showChrome {
                TopBar(app: app)
                    .padding(.top, app.headerOffset)
                    .clipped()
            }
            Group {
                if let id = app.productId {
                    ProductScreen(id: id).id(id)
                } else {
                    content
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if showChrome { BottomBar(app: app) }
        }
        .background(Color.screenBackground)
        .overlay { CartDrawer() }
        .sheet(item: Binding(get: { app.authReason }, set: { app.authReason = $0 })) { AuthSheet(reason: $0) }
        .overlay(alignment: .top) { TopToastHost(state: app.toast) }
    }

    @ViewBuilder private var content: some View {
        switch app.screen {
        case .cards: CardGallery()
        case .account: AccountScreen()
        case .home: HomeScreen()
        case .products: CatalogScreen()
        case .cart: CartScreen(onClose: { app.navigate(.products) }, onCheckout: { app.navigate(.checkout) })
        case .checkout: CheckoutScreen()
        case .favorites: FavoritesScreen()
        case .quiz: QuizScreen()
        case .collaborate, .routines: EmptyView()
        }
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.cairo(22, .bold)).foregroundStyle(Color.ink)
    }
}
