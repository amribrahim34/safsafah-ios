import Foundation

private func load<T: Decodable>(_ defaults: UserDefaults, _ key: String) -> [T] {
    defaults.data(forKey: key).flatMap { try? JSONDecoder().decode([T].self, from: $0) } ?? []
}

/// The local cart, kept on the phone.
public final class CartStore {
    private let defaults: UserDefaults
    private static let key = "cart.items"
    public var onChange: (([CartItem]) -> Void)?
    public private(set) var items: [CartItem] {
        didSet {
            defaults.set(try? JSONEncoder().encode(items), forKey: Self.key)
            onChange?(items)
        }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        items = load(defaults, Self.key)
    }

    public func add(_ item: CartItem) {
        if let i = items.firstIndex(where: { $0.productId == item.productId }) {
            items[i].qty += item.qty
        } else {
            var item = item
            if item.id == 0 { item.id = (items.map(\.id).max() ?? 0) + 1 }
            items.append(item)
        }
    }

    /// Zero or less removes the line.
    public func setQty(productId: String, _ qty: Int) {
        guard let i = items.firstIndex(where: { $0.productId == productId }) else { return }
        if qty <= 0 { remove(productId: productId) } else { items[i].qty = qty }
    }

    public func remove(productId: String) { items.removeAll { $0.productId == productId } }
    public func clear() { items = [] }
}

public struct Favorite: Codable, Equatable, Sendable {
    public let productId, nameAr, nameEn, brandAr, brandEn: String
    public let price: Double
    public let imageUrl: String
    public let rating: Double

    public init(_ product: Product) {
        productId = product.id
        nameAr = product.nameAr
        nameEn = product.nameEn
        brandAr = product.brandAr
        brandEn = product.brandEn
        price = product.price
        imageUrl = product.imageUrl
        rating = product.rating
    }
}

public final class FavoriteStore {
    private let defaults: UserDefaults
    private static let key = "favorites"
    public var onChange: (([Favorite]) -> Void)?
    public private(set) var items: [Favorite] {
        didSet {
            defaults.set(try? JSONEncoder().encode(items), forKey: Self.key)
            onChange?(items)
        }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        items = load(defaults, Self.key)
    }

    /// A product already saved is replaced.
    public func add(_ favorites: [Favorite]) {
        var all = items
        for favorite in favorites {
            if let i = all.firstIndex(where: { $0.productId == favorite.productId }) {
                all[i] = favorite
            } else {
                all.append(favorite)
            }
        }
        items = all
    }

    public func remove(productId: String) { items.removeAll { $0.productId == productId } }
    public func clear() { items = [] }
    public func contains(_ productId: String) -> Bool { items.contains { $0.productId == productId } }
}
