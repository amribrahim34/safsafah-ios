import Foundation

public final class ProductRepository {
    private let api: APIClient
    private let favorites: FavoriteStore
    private let session: SessionManager
    private static let skin = "skin"

    public init(api: APIClient, favorites: FavoriteStore, session: SessionManager) {
        self.api = api
        self.favorites = favorites
        self.session = session
    }

    public func products(_ query: ProductQuery) async throws -> ProductPage {
        func list(_ ids: [Int]) -> [Int]? { ids.isEmpty ? nil : ids }
        let response = try await api.products(
            page: query.page, limit: query.limit, searchQuery: query.searchQuery.flatMap { $0.isBlank ? nil : $0 },
            categoryIds: list(query.categoryIds), brandIds: list(query.brandIds),
            skinTypeIds: list(query.skinTypeIds), skinConcernIds: list(query.skinConcernIds),
            activeIngredientIds: list(query.activeIngredientIds), minPrice: query.minPrice, maxPrice: query.maxPrice,
            recommended: query.recommended ? 1 : nil, sale: query.onSale ? 1 : nil
        )
        return ProductPage(
            products: response.data.map { $0.toModel() },
            currentPage: response.meta?.current_page ?? query.page,
            hasNextPage: response.meta == nil ? false : response.hasNextPage,
            total: response.meta?.total ?? response.data.count
        )
    }

    public func details(id: String) async throws -> Product { try await api.productDetails(id: id).data.toModel() }
    public func homeSections() async throws -> [HomeSection] { try await api.homeSections().data.map { $0.toModel() } }
    public func newArrivals() async throws -> [Product] { try await api.newArrivals().data.map { $0.toModel() } }
    public func bestSellers() async throws -> [Product] { try await api.bestSellers().data.map { $0.toModel() } }
    public func homeCategories() async throws -> [Category] { try await api.homeCategories().data.map { $0.toModel() } }
    public func homeBrands() async throws -> [Brand] { try await api.homeBrands().data.map { $0.toModel() } }
    public func settings() async throws -> AppSettings { try await api.settings().data.toModel() }

    public func filterOptions() async throws -> FilterOptions {
        var options = FilterOptions()
        options.categories = try await api.categories().data.map { $0.toModel() }
        options.brands = try await api.brands().data.map { $0.toModel() }
        options.skinTypes = try await api.skinTypes(target: Self.skin).data.map { $0.toModel() }
        options.skinConcerns = try await api.skinConcerns(target: Self.skin).data.map { $0.toModel() }
        // Optional groups: a failure here (an older backend) must not hide the other filters.
        options.hairTypes = (try? await api.hairTypes().data.map { $0.toModel() }) ?? []
        options.hairConcerns = (try? await api.hairConcerns().data.map { $0.toModel() }) ?? []
        options.activeIngredients = try await api.activeIngredients().data.map { $0.toModel() }
        return options
    }

    // MARK: - Favorites / wishlist

    /// Saved on the phone at once; the account is told when signed in, and a failure there is ignored.
    public func toggleFavorite(_ product: Product) async {
        let adding = !favorites.contains(product.id)
        if adding {
            favorites.add([Favorite(product)])
        } else {
            favorites.remove(productId: product.id)
        }
        guard session.isLoggedIn, let id = Int(product.id) else { return }
        if adding {
            _ = try? await api.addToWishlist(productId: id)
        } else {
            _ = try? await api.removeFromWishlist(productId: id)
        }
    }

    /// Signed in, the account's wishlist replaces the phone's list.
    public func syncWishlist() async {
        guard session.isLoggedIn, let products = try? await api.wishlist().data.map({ $0.toModel() }) else { return }
        favorites.clear()
        favorites.add(products.map(Favorite.init))
    }
}

public extension Favorite {
    func toProduct() -> Product {
        Product(id: productId, nameAr: nameAr, nameEn: nameEn, brandAr: brandAr, brandEn: brandEn,
                price: price, rating: rating, imageUrl: imageUrl, isInWishlist: true)
    }
}
