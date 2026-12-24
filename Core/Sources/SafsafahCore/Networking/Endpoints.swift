import Foundation

public struct MessageResponse: Decodable {
    public let message: String?
}

private func items(_ name: String, _ values: [Int]?) -> [URLQueryItem] {
    (values ?? []).map { URLQueryItem(name: name, value: String($0)) }
}

private func item(_ name: String, _ value: CustomStringConvertible?) -> [URLQueryItem] {
    value.map { [URLQueryItem(name: name, value: $0.description)] } ?? []
}

private func segment(_ value: String) -> String {
    var allowed = CharacterSet.urlPathAllowed
    allowed.remove("/")
    return value.addingPercentEncoding(withAllowedCharacters: allowed) ?? value
}

// MARK: - Catalog

public extension APIClient {
    /// `recommended` and `sale` are sent as 1 or left out: Laravel rejects "true"/"false".
    func products(
        page: Int = 1, limit: Int = 12, searchQuery: String? = nil, categoryIds: [Int]? = nil,
        brandIds: [Int]? = nil, skinTypeIds: [Int]? = nil, skinConcernIds: [Int]? = nil,
        activeIngredientIds: [Int]? = nil, minPrice: Double? = nil, maxPrice: Double? = nil,
        recommended: Int? = nil, sale: Int? = nil
    ) async throws -> Page<ProductDTO> {
        var query = item("page", page) + item("limit", limit) + item("searchQuery", searchQuery)
        query += items("categoryIds[]", categoryIds) + items("brandIds[]", brandIds)
        query += items("skinTypeIds[]", skinTypeIds) + items("skinConcernIds[]", skinConcernIds)
        query += items("activeIngredientIds[]", activeIngredientIds)
        query += item("minPrice", minPrice) + item("maxPrice", maxPrice)
        query += item("recommended", recommended) + item("sale", sale)
        return try await get("products", query: query)
    }

    func productDetails(id: String) async throws -> DataEnvelope<ProductDTO> { try await get("products/\(segment(id))") }
    func homeSections() async throws -> DataEnvelope<[HomeSectionDTO]> { try await get("home/sections") }
    func newArrivals() async throws -> DataEnvelope<[ProductDTO]> { try await get("home/new-arrival-products") }
    func bestSellers() async throws -> DataEnvelope<[ProductDTO]> { try await get("home/best-seller-products") }
    func homeCategories() async throws -> DataEnvelope<[CategoryDTO]> { try await get("home/categories") }
    func homeBrands() async throws -> DataEnvelope<[BrandDTO]> { try await get("home/brands") }
    func settings() async throws -> DataEnvelope<SettingsDTO> { try await get("settings") }
    func categories() async throws -> DataEnvelope<[CategoryDTO]> { try await get("filters/categories") }
    func brands() async throws -> DataEnvelope<[BrandDTO]> { try await get("filters/brands") }

    /// `target` "skin" | "hair"; nil returns both groups.
    func skinTypes(target: String? = nil) async throws -> DataEnvelope<[SkinAttributeDTO]> {
        try await get("filters/skin-types", query: item("target", target))
    }

    func skinConcerns(target: String? = nil) async throws -> DataEnvelope<[SkinAttributeDTO]> {
        try await get("filters/skin-concerns", query: item("target", target))
    }

    func hairTypes() async throws -> DataEnvelope<[SkinAttributeDTO]> { try await get("filters/hair-types") }
    func hairConcerns() async throws -> DataEnvelope<[SkinAttributeDTO]> { try await get("filters/hair-concerns") }
    func activeIngredients() async throws -> DataEnvelope<[NamedRefDTO]> { try await get("filters/active-ingredients") }

    // MARK: - Routines

    func routines(
        target: String? = nil, skinTypeIds: [Int]? = nil, skinConcernIds: [Int]? = nil, limit: Int? = nil
    ) async throws -> DataEnvelope<[RoutineDTO]> {
        var query = item("target", target) + items("skinTypeIds[]", skinTypeIds)
        query += items("skinConcernIds[]", skinConcernIds) + item("limit", limit)
        return try await get("routines", query: query)
    }

    func routine(slug: String) async throws -> DataEnvelope<RoutineDTO> { try await get("routines/\(segment(slug))") }

    // MARK: - Back in stock

    public func requestStockAlert(productId: String, email: String?, mobile: String?) async throws {
        var body: [String: String] = [:]
        body["email"] = email
        body["mobile"] = mobile
        let _: AcceptedResponse = try await post("products/\(segment(productId))/stock-alert", body: body)
    }

    // MARK: - Wishlist

    func wishlist() async throws -> DataEnvelope<[ProductDTO]> { try await get("wishlist") }
    func addToWishlist(productId: Int) async throws -> MessageResponse { try await post("wishlist/\(productId)") }
    func removeFromWishlist(productId: Int) async throws -> MessageResponse { try await delete("wishlist/\(productId)") }

    // MARK: - Cart and orders

    /// Guest checkout: creates a real order. Never call it on production from tests.
    func placeGuestOrder(_ body: GuestOrderRequestDTO) async throws -> GuestOrderResponseDTO {
        try await post("orders/guest", body: body)
    }

    func placeOrder(_ body: StoreOrderRequestDTO) async throws -> DataEnvelope<OrderDTO> {
        try await post("orders", body: body)
    }

    func orders() async throws -> Page<OrderDTO> { try await get("orders/paginated") }
    func cart() async throws -> DataEnvelope<CartDTO> { try await get("cart") }

    func addCartItem(productId: Int, quantity: Int) async throws -> DataEnvelope<CartDTO> {
        try await post("cart/items", body: AddCartItemDTO(productId: productId, quantity: quantity))
    }

    func removeCartItem(id: Int) async throws -> DataEnvelope<CartDTO> { try await delete("cart/items/\(id)") }

    func applyPromoCode(_ code: String) async throws -> DataEnvelope<CartDTO> {
        try await post("cart/promo-code", body: PromoCodeRequestDTO(code: code))
    }

    func removePromoCode() async throws -> DataEnvelope<CartDTO> { try await delete("cart/promo-code") }
    func points() async throws -> DataEnvelope<PointsSummaryDTO> { try await get("points") }

    // MARK: - Account

    func login(_ body: LoginRequestDTO) async throws -> AuthResponseDTO { try await post("auth/login", body: body) }
    func register(_ body: RegisterRequestDTO) async throws -> AuthResponseDTO { try await post("auth/register", body: body) }
    func beautyProfile() async throws -> DataEnvelope<BeautyProfileDTO> { try await get("beauty-profile") }

    func storeBeautyProfile(_ body: StoreBeautyProfileDTO) async throws -> DataEnvelope<BeautyProfileDTO> {
        try await post("beauty-profile", body: body)
    }
}

/// A reply whose body nobody reads.
struct AcceptedResponse: Decodable {}
