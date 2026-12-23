import SafsafahCore
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        // Checkout has its own back row and no bars.
        let showChrome = app.screen != .checkout
        VStack(spacing: 0) {
            if showChrome {
                TopBar(app: app)
                    .padding(.top, app.headerOffset)
                    .clipped()
            }
            content.frame(maxWidth: .infinity, maxHeight: .infinity)
            if showChrome { BottomBar(app: app) }
        }
        .background(Color.screenBackground)
        .overlay(alignment: .top) { TopToastHost(state: app.toast) }
    }

    @ViewBuilder private var content: some View {
        switch app.screen {
        case .cards: CardGallery()
        case .account:
            VStack(spacing: 16) {
                title(L("حسابي", "Account"))
                LanguageSwitch().padding(.horizontal, 16)
            }
        case .home: title(L("الرئيسية", "Home"))
        case .products: title(L("المنتجات", "Catalog"))
        case .cart: title(L("السلة", "Cart"))
        // Filled in by their own phases.
        case .favorites: title(L("المفضلة", "Favorites"))
        case .quiz, .collaborate, .routines, .checkout: EmptyView()
        }
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.cairo(22, .bold)).foregroundStyle(Color.ink)
    }
}
