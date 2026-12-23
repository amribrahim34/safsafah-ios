import Foundation

public struct CheckoutState: Equatable, Sendable {
    public var promo: PromoQuote?
    public var promoError: String?
    public var isApplyingPromo = false
    /// A guest typed a code: it needs an account.
    public var promoNeedsLogin = false
    public var points: PointsInfo?
    public var usePoints = false
    public var isPlacingOrder = false
    public var placedOrder: Order?
    public var error: String?

    public init() {}
}

/// Promo code, points and order placement. The app's view model mirrors `state` through `onChange`.
@MainActor
public final class CheckoutFlow {
    public private(set) var state = CheckoutState() {
        didSet { onChange?(state) }
    }
    public var onChange: ((CheckoutState) -> Void)?

    private let orders: OrderService
    private let cart: CartStore
    private let session: SessionStatus
    private let pendingPromo: PendingPromoStore
    private let analytics: Analytics
    private var applyAfterLogin = false

    public init(
        orders: OrderService, cart: CartStore, session: SessionStatus, pendingPromo: PendingPromoStore,
        analytics: Analytics = Analytics()
    ) {
        self.analytics = analytics
        self.orders = orders
        self.cart = cart
        self.session = session
        self.pendingPromo = pendingPromo
    }

    public var savedCode: String { pendingPromo.code }

    /// A quote is only good for the cart it was made for.
    public func cartChanged() {
        state.promo = nil
        state.promoError = nil
    }

    public func sessionChanged() async {
        if !session.isLoggedIn {
            state.promo = nil
            state.points = nil
            state.usePoints = false
        } else if applyAfterLogin {
            applyAfterLogin = false
            await applyPromo(savedCode)
        }
    }

    /// Forgets the last order and its error.
    public func reset() {
        state.placedOrder = nil
        state.error = nil
    }

    public func begin() async {
        reset()
        await loadPoints()
        await restorePromo()
        analytics.track(.beginCheckout(cart.items.map(AnalyticsItem.init)))
    }

    public func setUsePoints(_ on: Bool) {
        state.usePoints = on
    }

    public func loadPoints() async {
        guard session.isLoggedIn else {
            state.points = nil
            state.usePoints = false
            return
        }
        if let info = try? await orders.points() { state.points = info }
    }

    public func applyPromo(_ raw: String) async {
        let code = raw.trimmed.uppercased()
        let items = cart.items
        guard !items.isEmpty, !code.isEmpty, !state.isApplyingPromo else { return }
        state.promoError = nil
        guard session.isLoggedIn else {
            pendingPromo.code = code
            applyAfterLogin = true
            state.promoNeedsLogin = true
            return
        }
        state.isApplyingPromo = true
        state.promoNeedsLogin = false
        await quote(code, items)
    }

    public func removePromo() async {
        guard !state.isApplyingPromo, !state.isPlacingOrder else { return }
        state.isApplyingPromo = true
        state.promoError = nil
        do {
            try await orders.removePromo()
            state.promo = nil
        } catch {
            state.promoError = message(error, L("ما قدرناش نشيل الكود، حاولي تاني.", "Could not remove the code. Try again."))
        }
        state.isApplyingPromo = false
    }

    public func placeOrder(name: String, address: String, phone: String, notes: String) async {
        let items = cart.items
        guard !items.isEmpty, !state.isPlacingOrder, !state.isApplyingPromo else { return }
        let reported = items.map(AnalyticsItem.init)
        analytics.track(.addPaymentInfo(type: "cod", items: reported))
        state.isPlacingOrder = true
        state.error = nil
        let info = CheckoutInfo(name: name.trimmed, mobile: phone.trimmed, address: address.trimmed,
                                notes: notes.nonBlank?.trimmed, usePoints: state.usePoints && session.isLoggedIn)
        do {
            let order = try await orders.placeOrder(info, items: items)
            analytics.track(.purchase(orderId: order.id, value: order.total, shipping: order.shipping, items: reported))
            if state.promo?.code.caseInsensitiveCompare(savedCode) == .orderedSame { pendingPromo.code = "" }
            cart.clear()
            state.placedOrder = order
            state.usePoints = false
            state.isPlacingOrder = false
            if order.pointsRedeemed > 0 { await loadPoints() }
        } catch {
            state.isPlacingOrder = false
            state.error = message(error, L("تعذّر إرسال الطلب، حاولي مرة أخرى.",
                                           "Could not place your order. Please try again."))
        }
    }

    private func quote(_ code: String, _ items: [CartItem], dropIfRejected: Bool = false) async {
        do {
            state.promo = try await orders.applyPromo(code, items: items)
        } catch {
            if dropIfRejected, case APIError.server(422, _) = error { try? await orders.removePromo() }
            state.promoError = message(error, L("الكود غير صالح أو منتهي.", "This code is invalid or expired."))
        }
        state.isApplyingPromo = false
    }

    /// A code still on the server cart, applied here earlier or on the website.
    private func restorePromo() async {
        let items = cart.items
        guard session.isLoggedIn, state.promo == nil, !state.isApplyingPromo, !items.isEmpty else { return }
        state.isApplyingPromo = true
        state.promoError = nil
        if let code = try? await orders.appliedPromo() {
            await quote(code, items, dropIfRejected: true)
        } else {
            state.isApplyingPromo = false
        }
    }

    /// The server's own words when it has them.
    private func message(_ error: Error, _ fallback: String) -> String {
        switch error as? APIError {
        case .server(_, let message?): return message
        case .network?: return APIError.network.userMessage
        default: return fallback
        }
    }
}
