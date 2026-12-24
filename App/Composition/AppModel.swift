import Foundation
import Observation
import SafsafahCore

/// Builds the app's objects once and connects the ones that react to each other.
@Observable
final class AppModel {
    let router = AppRouter()
    let toast = ToastState()
    let analytics = AnalyticsSetup.make()
    let cart: CartModel
    let favorites: FavoritesModel

    let session: SessionManager
    let products: ProductRepository
    let auth: AuthRepository
    let stockAlerts: StockAlertService
    let home: HomeModel
    let catalog: CatalogModel
    let checkout: CheckoutStore
    let quiz: QuizStore
    let routineModel: RoutineModel
    let collaborator: CollaboratorStore

    /// The signed-in shopper, mirrored from the session so views redraw.
    private(set) var user: AuthUser?
    /// The store's contact links.
    private(set) var settings: AppSettings?

    @MainActor
    init() {
        let session = SessionManager()
        let cartStore = CartStore()
        let favoriteStore = FavoriteStore()
        #if DEBUG
        let api = session.client(session: UITestMode.isOn ? FakeServer.session() : nil)
        #else
        let api = session.client()
        #endif
        let products = ProductRepository(api: api, favorites: favoriteStore, session: session)
        let routines = RoutineRepository(api: api)
        let checkout = CheckoutStore(flow: CheckoutFlow(
            orders: OrderRepository(api: api, session: session), cart: cartStore, session: session,
            pendingPromo: PendingPromoStore(), analytics: analytics
        ))

        self.session = session
        self.products = products
        self.checkout = checkout
        auth = AuthRepository(api: api, session: session)
        stockAlerts = api
        cart = CartModel(store: cartStore, toast: toast, analytics: analytics) { checkout.cartChanged() }
        favorites = FavoritesModel(store: favoriteStore, repository: products, analytics: analytics)
        home = HomeModel(repository: products)
        catalog = CatalogModel(repository: products, session: session)
        routineModel = RoutineModel(repository: routines)
        collaborator = CollaboratorStore(flow: CollaboratorFlow(service: CollaboratorRepository(api: api)))
        quiz = QuizStore(model: QuizModel(
            api: api, routines: routines, drafts: QuizDraftStore(), session: session,
            filterOptions: { try await products.filterOptions() },
            matchProducts: { try await products.products($0) }
        ))
        user = session.state.user
        if let user { analytics.identify(userId: user.id) }

        // Signing in brings the account's wishlist; signing out empties the phone's.
        session.observe { [weak self, analytics, products, favoriteStore, catalog, checkout] state in
            if let id = state.user?.id { analytics.identify(userId: id) } else { analytics.reset() }
            Task { @MainActor in
                self?.user = state.user
                if state.isLoggedIn {
                    await products.syncWishlist()
                } else {
                    favoriteStore.clear()
                }
                catalog.sessionChanged()
                await checkout.sessionChanged()
            }
        }
        Task { @MainActor in await products.syncWishlist() }
        Task { @MainActor [weak self] in
            let settings = try? await products.settings()
            self?.settings = settings
        }
    }

    /// The copy of a product some list already has, to show while its details load.
    func listed(_ id: String) -> Product? {
        let lists = [catalog.products, home.newArrivals, home.bestSellers] + home.sections.map(\.products)
        return lists.joined().first { $0.id == id && !$0.descriptionAr.isEmpty }
    }

    /// The page that goes with a chat message: what is open, or the tab's page on the website.
    var chatPageURL: String {
        let isArabic = AppLanguage.current() == .ar
        if let id = router.productId {
            return listed(id).map { Site.productURL($0.slug(isArabic)) } ?? Site.url("")
        }
        if let slug = router.routineSlug { return Site.routineURL(slug) }
        switch router.screen {
        case .products: return Site.url("catalog")
        case .routines: return Site.url("routines")
        case .cart: return Site.url("cart")
        default: return Site.url("")
        }
    }

    @MainActor
    func signOut() {
        auth.logout()
        quiz.model.retake()
        router.navigate(.home)
    }

    func openCatalog(_ filters: CatalogFilters = CatalogFilters()) {
        catalog.showOnly(filters)
        router.navigate(.products)
    }

    /// What every product card can do.
    var cardActions: CardActions {
        CardActions(
            onOpen: { [router] in router.productId = $0.id },
            onToggleFavorite: favorites.toggle,
            onAddToCart: cart.add,
            onOrderNow: session.isLoggedIn ? nil : { [cart, router] product in
                cart.add(product)
                if product.inStock { router.navigate(.checkout) }
            },
            qty: cart.qty,
            onChangeQty: { [cart] product, qty in cart.setQty(product.id, qty) }
        )
    }
}
