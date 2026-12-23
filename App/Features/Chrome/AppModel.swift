import Foundation
import Observation
import SafsafahCore

enum Screen: String {
    case home, products, favorites, quiz, account, collaborate, routines, cart, checkout
    /// Not a real screen: product cards for CI screenshots.
    case cards
}

/// What the whole app shares: where the shopper is, the cart, favorites, session and toast.
@Observable
final class AppModel {
    let session: SessionManager
    let api: APIClient
    let cart: CartStore
    let favorites: FavoriteStore
    let toast = ToastState()
    let products: ProductRepository
    let home: HomeModel

    var screen: Screen
    /// The open product page; it covers every screen.
    var productId: String?
    var cartOpen = false
    /// Set to open the sign-in sheet.
    var authReason: AuthReason?
    let checkout: CheckoutModel
    let auth: AuthRepository
    let routines: RoutineRepository
    let quiz: QuizStore
    /// The signed-in shopper, mirrored from the session so views redraw.
    private(set) var user: AuthUser?
    private(set) var cartItems: [CartItem]
    private(set) var favoriteProducts: [Product]
    private(set) var favoriteIds: Set<String>
    let catalog: CatalogModel
    /// How far the header has slid up, from 0 down to minus its height.
    var headerOffset: CGFloat = 0

    @MainActor
    init() {
        let session = SessionManager()
        let cart = CartStore()
        let favorites = FavoriteStore()
        self.session = session
        let api = session.client()
        self.api = api
        let products = ProductRepository(api: api, favorites: favorites, session: session)
        self.products = products
        home = HomeModel(repository: products)
        let catalog = CatalogModel(repository: products, session: session)
        self.catalog = catalog
        let checkout = CheckoutModel(orders: OrderRepository(api: api, session: session), cart: cart, session: session)
        self.checkout = checkout
        auth = AuthRepository(api: api, session: session)
        user = session.state.user
        let routines = RoutineRepository(api: api)
        self.routines = routines
        quiz = QuizStore(model: QuizModel(
            api: api, routines: routines, drafts: QuizDraftStore(), session: session,
            filterOptions: { try await products.filterOptions() },
            matchProducts: { try await products.products($0) }
        ))
        self.cart = cart
        self.favorites = favorites
        // `-screen <name>` picks the first screen (used by CI screenshots).
        screen = UserDefaults.standard.string(forKey: "screen").flatMap(Screen.init) ?? .home
        cartItems = cart.items
        favoriteProducts = favorites.items.map { $0.toProduct() }
        favoriteIds = Set(favorites.items.map(\.productId))
        cart.onChange = { [weak self] in
            self?.cartItems = $0
            checkout.cartChanged()
        }
        favorites.onChange = { [weak self] items in
            self?.favoriteProducts = items.map { $0.toProduct() }
            self?.favoriteIds = Set(items.map(\.productId))
        }
        // Signing in brings the account's wishlist; signing out empties the phone's.
        session.observe { [weak self, products, favorites, catalog, checkout] state in
            Task { @MainActor in
                self?.user = state.user
                if state.isLoggedIn {
                    await products.syncWishlist()
                } else {
                    favorites.clear()
                }
                catalog.sessionChanged()
                checkout.sessionChanged()
            }
        }
        Task { @MainActor in await products.syncWishlist() }
    }

    var cartCount: Int { cartItems.reduce(0) { $0 + $1.qty } }

    /// The copy of a product some list already has, to show while its details load.
    func listed(_ id: String) -> Product? {
        let lists = [catalog.products, home.newArrivals, home.bestSellers] + home.sections.map(\.products)
        return lists.joined().first { $0.id == id && !$0.descriptionAr.isEmpty }
    }

    func navigate(_ screen: Screen) {
        productId = nil
        cartOpen = false
        headerOffset = 0
        self.screen = screen
    }

    func qty(_ productId: String) -> Int { cartItems.first { $0.productId == productId }?.qty ?? 0 }

    func addToCart(_ product: Product) {
        guard product.inStock else {
            toast.show(L("المنتج غير متوفر حالياً", "This product is out of stock"), .error)
            return
        }
        cart.add(CartItem(
            productId: product.id, productNameAr: product.nameAr, productNameEn: product.nameEn,
            price: product.price, qty: 1, imageUrl: product.imageUrl,
            brandAr: product.brandAr, brandEn: product.brandEn
        ))
        let english = product.nameEn.trimmingCharacters(in: .whitespaces).isEmpty ? "Item" : product.nameEn
        toast.show(L("تمت إضافة \(product.nameAr) إلى السلة", "\(english) added to cart"))
    }

    func setQty(_ product: Product, _ qty: Int) { cart.setQty(productId: product.id, qty) }

    func toggleFavorite(_ product: Product) {
        Task { @MainActor in await products.toggleFavorite(product) }
    }

    @MainActor
    func signOut() {
        auth.logout()
        quiz.model.retake()
        navigate(.home)
    }

    func openCatalog(_ filters: CatalogFilters = CatalogFilters()) {
        catalog.showOnly(filters)
        navigate(.products)
    }

    var cardActions: CardActions {
        CardActions(
            onOpen: { [weak self] in self?.productId = $0.id }, onToggleFavorite: toggleFavorite, onAddToCart: addToCart,
            onOrderNow: session.isLoggedIn ? nil : { [weak self] product in
                guard let self else { return }
                addToCart(product)
                if product.inStock { navigate(.checkout) }
            },
            qty: qty, onChangeQty: setQty
        )
    }
}
