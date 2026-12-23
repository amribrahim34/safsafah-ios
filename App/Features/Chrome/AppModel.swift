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

    var screen: Screen
    private(set) var cartItems: [CartItem]
    private(set) var favoriteIds: Set<String>
    /// How far the header has slid up, from 0 down to minus its height.
    var headerOffset: CGFloat = 0

    init() {
        let session = SessionManager()
        let cart = CartStore()
        let favorites = FavoriteStore()
        self.session = session
        api = session.client()
        self.cart = cart
        self.favorites = favorites
        // `-screen <name>` picks the first screen (used by CI screenshots).
        screen = UserDefaults.standard.string(forKey: "screen").flatMap(Screen.init) ?? .home
        cartItems = cart.items
        favoriteIds = Set(favorites.items.map(\.productId))
        cart.onChange = { [weak self] in self?.cartItems = $0 }
        favorites.onChange = { [weak self] in self?.favoriteIds = Set($0.map(\.productId)) }
    }

    var cartCount: Int { cartItems.reduce(0) { $0 + $1.qty } }

    func navigate(_ screen: Screen) {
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
        if favorites.contains(product.id) {
            favorites.remove(productId: product.id)
        } else {
            favorites.add([Favorite(product)])
        }
    }
}
