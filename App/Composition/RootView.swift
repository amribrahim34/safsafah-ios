import SafsafahCore
import SwiftUI

struct RootView: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(ToastState.self) private var toast

    var body: some View {
        if router.showsOnboarding {
            OnboardingScreen()
        } else {
            shop
        }
    }

    private var shop: some View {
        // Checkout has its own back row and no bars.
        let showChrome = router.screen != .checkout && router.productId == nil
        return VStack(spacing: 0) {
            // A routine's page has its own back row, but keeps the bottom bar.
            if showChrome && router.routineSlug == nil {
                TopBar()
                    .padding(.top, router.headerOffset)
                    .clipped()
            }
            Group {
                if let id = router.productId {
                    ProductScreen(id: id).id(id)
                } else if let slug = router.routineSlug {
                    RoutineDetailScreen(slug: slug).id(slug)
                } else {
                    content
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottomTrailing) { chatButton }
            if showChrome { BottomBar() }
        }
        .background(Color.screenBackground)
        .onChange(of: router.screen, initial: true) {
            app.analytics.track(.screen(router.screen.rawValue.capitalized))
        }
        .overlay { CartDrawer() }
        .sheet(item: Binding(get: { router.authReason }, set: { router.authReason = $0 })) { AuthSheet(reason: $0) }
        .sheet(item: Binding(get: { router.shareTarget }, set: { router.shareTarget = $0 })) { ShareSheet(target: $0) }
        .sheet(isPresented: Binding(get: { router.chatOpen }, set: { router.chatOpen = $0 })) {
            ChatSheet(pageURL: app.chatPageURL)
        }
        .overlay(alignment: .top) { TopToastHost(state: toast) }
    }

    @ViewBuilder private var content: some View {
        switch router.screen {
        case .cards: CardGallery()
        case .account: AccountScreen()
        case .home: HomeScreen()
        case .products: CatalogScreen()
        case .cart: CartScreen(onClose: { router.navigate(.products) }, onCheckout: { router.navigate(.checkout) })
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
        if router.screen != .checkout && router.screen != .quiz && chatAvailable(app.settings) {
            let ownBar = router.productId != nil || router.routineSlug != nil || router.screen == .cart
            ChatLauncher { router.chatOpen = true }
                .padding(.trailing, 16)
                .padding(.bottom, ownBar ? 96 : 16)
        }
    }
}
