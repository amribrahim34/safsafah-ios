import Observation
import SafsafahCore

/// The cart as the views see it, with the toast that confirms each change.
@Observable
final class CartModel {
    private(set) var items: [CartItem]
    private let store: CartStore
    private let toast: ToastState
    private let analytics: Analytics

    init(store: CartStore, toast: ToastState, analytics: Analytics, onChange: @escaping () -> Void) {
        self.analytics = analytics
        self.store = store
        self.toast = toast
        items = store.items
        store.onChange = { [weak self] in
            self?.items = $0
            onChange()
        }
    }

    var count: Int { items.reduce(0) { $0 + $1.qty } }
    var subtotal: Double { items.reduce(0) { $0 + $1.totalCost() } }

    func qty(_ productId: String) -> Int { items.first { $0.productId == productId }?.qty ?? 0 }

    func add(_ product: Product) {
        guard product.inStock else {
            toast.show(L("المنتج غير متوفر حالياً", "This product is out of stock"), .error)
            return
        }
        store.add(CartItem(product))
        analytics.track(.addToCart([AnalyticsItem(product)]))
        let english = product.nameEn.trimmingCharacters(in: .whitespaces).isEmpty ? "Item" : product.nameEn
        toast.show(L("تمت إضافة \(product.nameAr) إلى السلة", "\(english) added to cart"))
    }

    /// Adds one of each product that is not in the cart yet.
    func addRoutine(_ products: [Product], soldOut: Int) {
        let fresh = products.filter { qty($0.id) == 0 }
        fresh.forEach { store.add(CartItem($0)) }
        products.forEach { analytics.track(.addToCart([AnalyticsItem($0)])) }
        toast.show(routineAddedMessage(added: fresh.count, alreadyThere: products.count - fresh.count, soldOut: soldOut),
                   seconds: 2.8)
    }

    /// Zero removes the line.
    func setQty(_ productId: String, _ qty: Int) { store.setQty(productId: productId, qty) }

    func remove(_ productId: String) { store.remove(productId: productId) }
}
