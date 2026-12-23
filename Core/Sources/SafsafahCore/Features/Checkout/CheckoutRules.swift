import Foundation

/// Delivery is 50 EGP, free above 2000.
public func deliveryFee(for subtotal: Double) -> Double {
    subtotal > 2000 || subtotal == 0 ? 0 : 50
}

public func isEgyptMobile(_ text: String) -> Bool {
    text.trimmed.range(of: "^(\\+?20|0)?1[0125][0-9]{8}$", options: .regularExpression) != nil
}

/// What checkout shows. The server checks all of it again when the order is placed.
public struct CheckoutTotals: Equatable, Sendable {
    public let subtotal, shipping, promoDiscount: Double
    public let redeemablePoints: Int
    public let pointsDiscount, total: Double
    public var freeShipping: Bool { subtotal > 2000 }

    public init(cartSubtotal: Double, promo: PromoQuote?, points: PointsInfo?, usePoints: Bool) {
        subtotal = promo?.subtotal ?? cartSubtotal
        shipping = subtotal > 2000 ? 0 : 50
        promoDiscount = promo?.discount ?? 0
        redeemablePoints = points?.redeemableFor(subtotal - promoDiscount) ?? 0
        pointsDiscount = usePoints && redeemablePoints > 0 ? points?.discountFor(redeemablePoints) ?? 0 : 0
        total = subtotal - promoDiscount - pointsDiscount + shipping
    }
}
