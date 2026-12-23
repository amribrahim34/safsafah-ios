import Foundation

public final class OrderRepository {
    private let api: APIClient
    private let session: SessionManager

    public init(api: APIClient, session: SessionManager) {
        self.api = api
        self.session = session
    }

    /// Signed in: the server cart is made equal to the local one and ordered. Otherwise a guest order.
    public func placeOrder(_ info: CheckoutInfo, items: [CartItem]) async throws -> Order {
        let lines = try lines(items)
        if session.isLoggedIn {
            try await syncServerCart(lines)
            return try await api.placeOrder(StoreOrderRequestDTO(
                customerName: info.name, customerMobile: info.mobile, customerAddress: info.address,
                deliveryNotes: info.notes, paymentType: info.paymentType,
                usePoints: info.usePoints ? true : nil
            )).data.toModel()
        }
        let response = try await api.placeGuestOrder(GuestOrderRequestDTO(
            customerName: info.name, customerMobile: info.mobile, customerAddress: info.address,
            deliveryNotes: info.notes, paymentType: info.paymentType,
            items: lines.map { OrderItemRequestDTO(productId: $0.productId, quantity: $0.qty) }
        ))
        guard let order = response.order else { throw APIError.invalidResponse }
        return order.toModel()
    }

    /// Signed-in users only.
    public func applyPromo(_ code: String, items: [CartItem]) async throws -> PromoQuote {
        try await syncServerCart(lines(items))
        let cart = try await api.applyPromoCode(code.trimmed).data
        return PromoQuote(code: cart.promoCode ?? code.trimmed, subtotal: cart.subtotal?.value ?? 0,
                          discount: cart.discountAmount?.value ?? 0)
    }

    /// The code still on the server cart; nil if none.
    public func appliedPromo() async throws -> String? {
        guard session.isLoggedIn else { return nil }
        return try await api.cart().data.promoCode
    }

    public func removePromo() async throws { _ = try await api.removePromoCode() }

    /// Nil for guests.
    public func points() async throws -> PointsInfo? {
        guard session.isLoggedIn else { return nil }
        return try await api.points().data.toModel()
    }

    public func orders() async throws -> [Order] {
        guard session.isLoggedIn else { return [] }
        return try await api.orders().data.map { $0.toModel() }
    }

    private func lines(_ items: [CartItem]) throws -> [(productId: Int, qty: Int)] {
        let lines = items.compactMap { item in Int(item.productId).map { (productId: $0, qty: item.qty) } }
        guard !lines.isEmpty else { throw APIError.invalidResponse }
        return lines
    }

    /// Adding on top would double quantities on a retry.
    private func syncServerCart(_ lines: [(productId: Int, qty: Int)]) async throws {
        for line in try await api.cart().data.items ?? [] { _ = try await api.removeCartItem(id: line.id) }
        for line in lines { _ = try await api.addCartItem(productId: line.productId, quantity: line.qty) }
    }
}

public final class RoutineRepository {
    private let api: APIClient
    public init(api: APIClient) { self.api = api }

    /// `target` nil for both; best match first when types or concerns are given.
    public func list(
        target: String? = nil, skinTypeIds: Set<Int> = [], skinConcernIds: Set<Int> = [], limit: Int? = nil
    ) async throws -> [RoutineSummary] {
        let data = try await api.routines(
            target: target, skinTypeIds: Array(skinTypeIds), skinConcernIds: Array(skinConcernIds), limit: limit
        ).data
        // A routine with no steps has nothing to show or buy.
        return data.map { $0.toSummary() }.filter { $0.stepsCount > 0 }
    }

    public func details(slug: String) async throws -> RoutineDetail {
        try await api.routine(slug: slug).data.toDetail()
    }
}
