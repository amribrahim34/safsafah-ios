import Foundation
import Observation
import SafsafahCore

/// Promo code, points and order placement.
@Observable
final class CheckoutModel {
    private(set) var promo: PromoQuote?
    private(set) var promoError: String?
    private(set) var isApplyingPromo = false
    private(set) var promoNeedsLogin = false
    private(set) var points: PointsInfo?
    var usePoints = false
    private(set) var isPlacingOrder = false
    private(set) var placedOrder: Order?
    private(set) var error: String?

    private let orders: OrderRepository
    private let cart: CartStore
    private let session: SessionManager
    private var applyAfterLogin = false
    private static let codeKey = "checkout.pendingCode"

    /// A code typed before signing in, kept until it is used.
    var savedCode: String {
        get { UserDefaults.standard.string(forKey: Self.codeKey) ?? "" }
        set { UserDefaults.standard.set(newValue.isEmpty ? nil : newValue, forKey: Self.codeKey) }
    }

    init(orders: OrderRepository, cart: CartStore, session: SessionManager) {
        self.orders = orders
        self.cart = cart
        self.session = session
    }

    /// A quote is only good for the cart it was made for.
    func cartChanged() {
        promo = nil
        promoError = nil
    }

    func sessionChanged() {
        if !session.isLoggedIn {
            promo = nil
            points = nil
            usePoints = false
        } else if applyAfterLogin {
            applyAfterLogin = false
            applyPromo(savedCode)
        }
    }

    func reset() {
        placedOrder = nil
        error = nil
    }

    @MainActor
    func begin() async {
        reset()
        await loadPoints()
        await restorePromo()
    }

    @MainActor
    func loadPoints() async {
        guard session.isLoggedIn else {
            points = nil
            usePoints = false
            return
        }
        if let info = try? await orders.points() { points = info }
    }

    func applyPromo(_ raw: String) {
        let code = raw.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        let items = cart.items
        guard !items.isEmpty, !code.isEmpty, !isApplyingPromo else { return }
        promoError = nil
        guard session.isLoggedIn else {
            savedCode = code
            applyAfterLogin = true
            promoNeedsLogin = true
            return
        }
        isApplyingPromo = true
        promoNeedsLogin = false
        Task { @MainActor in await quote(code, items) }
    }

    @MainActor
    private func quote(_ code: String, _ items: [CartItem], dropIfRejected: Bool = false) async {
        do {
            promo = try await orders.applyPromo(code, items: items)
        } catch {
            if dropIfRejected, case APIError.server(422, _) = error { try? await orders.removePromo() }
            promoError = message(error, L("الكود غير صالح أو منتهي.", "This code is invalid or expired."))
        }
        isApplyingPromo = false
    }

    /// A code still on the server cart, applied here earlier or on the website.
    @MainActor
    private func restorePromo() async {
        let items = cart.items
        guard session.isLoggedIn, promo == nil, !isApplyingPromo, !items.isEmpty else { return }
        isApplyingPromo = true
        promoError = nil
        if let code = try? await orders.appliedPromo() {
            await quote(code, items, dropIfRejected: true)
        } else {
            isApplyingPromo = false
        }
    }

    func removePromo() {
        guard !isApplyingPromo, !isPlacingOrder else { return }
        isApplyingPromo = true
        promoError = nil
        Task { @MainActor in
            do {
                try await orders.removePromo()
                promo = nil
            } catch {
                promoError = message(error, L("ما قدرناش نشيل الكود، حاولي تاني.", "Could not remove the code. Try again."))
            }
            isApplyingPromo = false
        }
    }

    func placeOrder(name: String, address: String, phone: String, notes: String?) {
        let items = cart.items
        guard !items.isEmpty, !isPlacingOrder, !isApplyingPromo else { return }
        isPlacingOrder = true
        error = nil
        let info = CheckoutInfo(name: name, mobile: phone, address: address, notes: notes,
                                usePoints: usePoints && session.isLoggedIn)
        Task { @MainActor in
            do {
                let order = try await orders.placeOrder(info, items: items)
                if promo?.code.caseInsensitiveCompare(savedCode) == .orderedSame { savedCode = "" }
                cart.clear()
                placedOrder = order
                usePoints = false
                isPlacingOrder = false
                if order.pointsRedeemed > 0 { await loadPoints() }
            } catch {
                isPlacingOrder = false
                self.error = message(error, L("تعذّر إرسال الطلب، حاولي مرة أخرى.",
                                              "Could not place your order. Please try again."))
            }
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
