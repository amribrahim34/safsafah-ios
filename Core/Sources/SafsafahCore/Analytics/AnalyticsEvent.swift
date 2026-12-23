/// One product in an ecommerce event.
public struct AnalyticsItem: Equatable, Sendable, Encodable {
    public let id, name, brand: String
    public let price: Double
    public let quantity: Int

    public init(id: String, name: String, brand: String, price: Double, quantity: Int = 1) {
        self.id = id
        self.name = name
        self.brand = brand
        self.price = price
        self.quantity = quantity
    }

    private enum CodingKeys: String, CodingKey {
        case id = "item_id", name = "item_name", brand = "item_brand", price, quantity
    }
}

public extension AnalyticsItem {
    init(_ product: Product, quantity: Int = 1) {
        self.init(id: product.id, name: product.nameEn.isBlank ? product.nameAr : product.nameEn,
                  brand: product.brandEn.isBlank ? product.brandAr : product.brandEn,
                  price: product.price, quantity: quantity)
    }

    init(_ item: CartItem) {
        self.init(id: item.productId, name: item.productNameEn, brand: item.brandEn, price: item.price,
                  quantity: item.qty)
    }
}

public enum AnalyticsValue: Equatable, Sendable, Encodable {
    case text(String)
    case number(Double)
    case items([AnalyticsItem])

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .text(let value): try container.encode(value)
        case .number(let value): try container.encode(value)
        case .items(let value): try container.encode(value)
        }
    }
}

/// The events the shop reports, with the GA4 names the website and the Android app use.
public struct AnalyticsEvent: Equatable, Sendable {
    public let name: String
    public let properties: [String: AnalyticsValue]

    public static func screen(_ name: String) -> Self {
        Self(name: "screen_view", properties: ["screen_name": .text(name)])
    }
    public static func login(method: String) -> Self { Self(name: "login", properties: ["method": .text(method)]) }
    public static func signUp(method: String) -> Self { Self(name: "sign_up", properties: ["method": .text(method)]) }

    // Ecommerce events are nil when there are no items: there is nothing to report.
    public static func viewItem(_ item: AnalyticsItem) -> Self? { ecommerce("view_item", [item]) }
    public static func addToCart(_ items: [AnalyticsItem]) -> Self? { ecommerce("add_to_cart", items) }
    public static func addToWishlist(_ item: AnalyticsItem) -> Self? { ecommerce("add_to_wishlist", [item]) }
    public static func beginCheckout(_ items: [AnalyticsItem]) -> Self? { ecommerce("begin_checkout", items) }

    public static func addPaymentInfo(type: String, items: [AnalyticsItem]) -> Self? {
        ecommerce("add_payment_info", items, extra: ["payment_type": .text(type)])
    }

    public static func purchase(orderId: Int, value: Double, shipping: Double, items: [AnalyticsItem]) -> Self? {
        ecommerce("purchase", items, value: value,
                  extra: ["transaction_id": .text(String(orderId)), "shipping": .number(shipping)])
    }

    private static func ecommerce(
        _ name: String, _ items: [AnalyticsItem], value: Double? = nil, extra: [String: AnalyticsValue] = [:]
    ) -> Self? {
        guard !items.isEmpty else { return nil }
        let total = value ?? items.reduce(0) { $0 + $1.price * Double($1.quantity) }
        let base: [String: AnalyticsValue] = ["currency": .text("EGP"), "value": .number(total), "items": .items(items)]
        return Self(name: name, properties: base.merging(extra) { _, new in new })
    }
}
