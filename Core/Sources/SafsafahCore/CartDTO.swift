import Foundation

// MARK: - Requests (nil fields are left out of the JSON)

public struct OrderItemRequestDTO: Encodable {
    public let product_id: Int
    public let quantity: Int
    public init(productId: Int, quantity: Int) {
        product_id = productId
        self.quantity = quantity
    }
}

public struct GuestOrderRequestDTO: Encodable {
    public let customerName, customerMobile, customerAddress: String
    public let deliveryNotes: String?
    public let paymentType: String
    public let items: [OrderItemRequestDTO]
    public init(
        customerName: String, customerMobile: String, customerAddress: String,
        deliveryNotes: String? = nil, paymentType: String = "CASH_ON_DELIVERY", items: [OrderItemRequestDTO]
    ) {
        self.customerName = customerName
        self.customerMobile = customerMobile
        self.customerAddress = customerAddress
        self.deliveryNotes = deliveryNotes
        self.paymentType = paymentType
        self.items = items
    }
}

/// Signed-in checkout: the order is built from the server cart.
public struct StoreOrderRequestDTO: Encodable {
    public let customerName, customerMobile, customerAddress: String
    public let deliveryNotes: String?
    public let paymentType: String
    /// Left out when points are not used.
    public let usePoints: Bool?
    public init(
        customerName: String, customerMobile: String, customerAddress: String,
        deliveryNotes: String? = nil, paymentType: String = "CASH_ON_DELIVERY", usePoints: Bool? = nil
    ) {
        self.customerName = customerName
        self.customerMobile = customerMobile
        self.customerAddress = customerAddress
        self.deliveryNotes = deliveryNotes
        self.paymentType = paymentType
        self.usePoints = usePoints
    }
}

struct PromoCodeRequestDTO: Encodable { let code: String }
struct AddCartItemDTO: Encodable { let productId, quantity: Int }

// MARK: - Responses

public struct GuestOrderResponseDTO: Decodable {
    public let order: OrderDTO?
    public let token: String?
}

public struct OrderDTO: Decodable {
    public let id: Int
    var total, subtotal, shipping, discount, pointsDiscount: Num?
    var pointsRedeemed: Int?
    var status, createdAt: String?
    var items: [OrderItemDTO]?

    public func toModel() -> Order {
        Order(id: id, total: total?.value ?? 0, subtotal: subtotal?.value ?? 0, shipping: shipping?.value ?? 0,
              discount: discount?.value ?? 0, pointsRedeemed: pointsRedeemed ?? 0,
              pointsDiscount: pointsDiscount?.value ?? 0, status: status ?? "", createdAt: createdAt ?? "",
              lines: (items ?? []).map { $0.toModel() })
    }
}

public struct OrderItemDTO: Decodable {
    public let id: Int
    var quantity: Int?
    var unitPrice, total: Num?
    var product: ProductSummaryDTO?

    public func toModel() -> OrderLine {
        OrderLine(quantity: quantity ?? 0, unitPrice: unitPrice?.value ?? 0, total: total?.value ?? 0,
                  productNameAr: product?.nameAr ?? "", productNameEn: product?.nameEn ?? "",
                  imageUrl: product?.image ?? "")
    }
}

public struct ProductSummaryDTO: Decodable {
    public let id: Int
    var nameAr, nameEn, image: String?
}

public struct PointsSummaryDTO: Decodable {
    var balance, minPointsToRedeem: Int?
    var balanceValue, pointValue, pointsPerEgp: Num?

    public func toModel() -> PointsInfo {
        PointsInfo(balance: balance ?? 0, balanceValue: balanceValue?.value ?? 0, pointValue: pointValue?.value ?? 0,
                   pointsPerEgp: pointsPerEgp?.value ?? 0, minPointsToRedeem: minPointsToRedeem ?? 0)
    }
}

/// The parts of the server cart the app reads.
public struct CartDTO: Decodable {
    public let cartId: Int?
    public let items: [CartLineDTO]?
    public let totalItems: Int?
    public let subtotal: Num?
    public let promoCode: String?
    public let discountAmount: Num?
    public let finalPrice: Num?
}

public struct CartLineDTO: Decodable {
    public let id: Int
    public let productId: Int?
    public let quantity: Int?
}
