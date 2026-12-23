import Observation
import SafsafahCore

@Observable
final class FavoritesModel {
    private(set) var products: [Product]
    private(set) var ids: Set<String>
    private let repository: ProductRepository
    private let analytics: Analytics

    init(store: FavoriteStore, repository: ProductRepository, analytics: Analytics) {
        self.analytics = analytics
        self.repository = repository
        products = store.items.map { $0.toProduct() }
        ids = Set(store.items.map(\.productId))
        store.onChange = { [weak self] items in
            self?.products = items.map { $0.toProduct() }
            self?.ids = Set(items.map(\.productId))
        }
    }

    func toggle(_ product: Product) {
        if !ids.contains(product.id) { analytics.track(.addToWishlist(AnalyticsItem(product))) }
        Task { @MainActor in await repository.toggleFavorite(product) }
    }
}
