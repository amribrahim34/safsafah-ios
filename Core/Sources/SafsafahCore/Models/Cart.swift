import Foundation

public struct CartItem: Codable, Equatable, Sendable {
    public var id: Int
    public var productId, productNameAr, productNameEn: String
    public var price: Double
    public var qty: Int
    public var imageUrl, brandAr, brandEn: String

    public init(
        id: Int = 0, productId: String, productNameAr: String, productNameEn: String, price: Double,
        qty: Int, imageUrl: String, brandAr: String, brandEn: String
    ) {
        self.id = id
        self.productId = productId
        self.productNameAr = productNameAr
        self.productNameEn = productNameEn
        self.price = price
        self.qty = qty
        self.imageUrl = imageUrl
        self.brandAr = brandAr
        self.brandEn = brandEn
    }

    public func productName(_ isArabic: Bool) -> String { isArabic ? productNameAr : productNameEn }
    public func brand(_ isArabic: Bool) -> String { isArabic ? brandAr : brandEn }
    public func totalCost() -> Double { price * Double(qty) }
}

public struct CheckoutInfo: Equatable, Sendable {
    public var name, mobile, address: String
    public var notes: String?
    public var paymentType: String
    /// Spend loyalty points on this order (signed-in only).
    public var usePoints: Bool

    public init(
        name: String, mobile: String, address: String, notes: String? = nil,
        paymentType: String = "CASH_ON_DELIVERY", usePoints: Bool = false
    ) {
        self.name = name
        self.mobile = mobile
        self.address = address
        self.notes = notes
        self.paymentType = paymentType
        self.usePoints = usePoints
    }
}

/// The server's totals with a promo code applied (subtotal is before product discounts).
public struct PromoQuote: Equatable, Sendable {
    public let code: String
    public let subtotal, discount: Double
    public init(code: String, subtotal: Double, discount: Double) {
        self.code = code
        self.subtotal = subtotal
        self.discount = discount
    }
}

public struct Order: Codable, Equatable, Identifiable, Sendable {
    public let id: Int
    public let total, subtotal, shipping, discount: Double
    public var pointsRedeemed = 0
    public var pointsDiscount = 0.0
    public let status, createdAt: String
    public var lines: [OrderLine] = []
}

public struct OrderLine: Codable, Equatable, Sendable {
    public let quantity: Int
    public let unitPrice, total: Double
    public let productNameAr, productNameEn, imageUrl: String
    public func productName(_ isArabic: Bool) -> String { isArabic ? productNameAr : productNameEn }
}

public struct PointsInfo: Equatable, Sendable {
    public let balance: Int
    /// What the balance is worth in EGP at checkout.
    public let balanceValue: Double
    /// EGP one point is worth; 0 means points cannot be spent right now.
    public let pointValue: Double
    public let pointsPerEgp: Double
    public let minPointsToRedeem: Int

    public init(balance: Int, balanceValue: Double, pointValue: Double, pointsPerEgp: Double, minPointsToRedeem: Int) {
        self.balance = balance
        self.balanceValue = balanceValue
        self.pointValue = pointValue
        self.pointsPerEgp = pointsPerEgp
        self.minPointsToRedeem = minPointsToRedeem
    }

    /// Points that can go towards `eligibleAmount` EGP of products. Same rule as the server.
    public func redeemableFor(_ eligibleAmount: Double) -> Int {
        guard pointValue > 0, eligibleAmount > 0 else { return 0 }
        let byAmount = Int(((eligibleAmount / pointValue * 1_000_000).rounded() / 1_000_000).rounded(.down))
        let most = min(balance, byAmount)
        return most < minPointsToRedeem ? 0 : most
    }

    public func discountFor(_ points: Int) -> Double { (Double(points) * pointValue * 100).rounded() / 100 }
}

public struct AuthUser: Codable, Equatable, Identifiable, Sendable {
    public let id: Int
    public let name, email, mobile: String
    public var points = 0
    public init(id: Int, name: String, email: String, mobile: String, points: Int = 0) {
        self.id = id
        self.name = name
        self.email = email
        self.mobile = mobile
        self.points = points
    }
}

public extension CartItem {
    /// One unit of a product.
    init(_ product: Product) {
        self.init(productId: product.id, productNameAr: product.nameAr, productNameEn: product.nameEn,
                  price: product.price, qty: 1, imageUrl: product.imageUrl,
                  brandAr: product.brandAr, brandEn: product.brandEn)
    }
}
