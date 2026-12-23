import SafsafahCore
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app

    var body: some View {
        // Checkout has its own back row and no bars.
        let showChrome = app.screen != .checkout && app.productId == nil
        VStack(spacing: 0) {
            // A routine's page has its own back row, but keeps the bottom bar.
            if showChrome && app.routineSlug == nil {
                TopBar(app: app)
                    .padding(.top, app.headerOffset)
                    .clipped()
            }
            Group {
                if let id = app.productId {
                    ProductScreen(id: id).id(id)
                } else if let slug = app.routineSlug {
                    RoutineDetailScreen(slug: slug).id(slug)
                } else {
                    content
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottomTrailing) { chatButton }
            if showChrome { BottomBar(app: app) }
        }
        .background(Color.screenBackground)
        .overlay { CartDrawer() }
        .sheet(item: Binding(get: { app.authReason }, set: { app.authReason = $0 })) { AuthSheet(reason: $0) }
        .sheet(item: Binding(get: { app.shareTarget }, set: { app.shareTarget = $0 })) { ShareSheet(target: $0) }
        .sheet(isPresented: Binding(get: { app.chatOpen }, set: { app.chatOpen = $0 })) {
            ChatSheet(pageURL: app.chatPageURL)
        }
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
        case .routines: RoutinesScreen()
        case .collaborate: CollaboratorScreen()
        }
    }

    /// Not while ordering or taking the quiz, like the website. Pages with their own bar along
    /// the bottom lift the button clear of it.
    @ViewBuilder private var chatButton: some View {
        if app.screen != .checkout && app.screen != .quiz && chatAvailable(app.settings) {
            let ownBar = app.productId != nil || app.routineSlug != nil || app.screen == .cart
            ChatLauncher { app.chatOpen = true }
                .padding(.trailing, 16)
                .padding(.bottom, ownBar ? 96 : 16)
        }
    }
}
