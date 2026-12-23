import Observation
import SafsafahCore

@Observable
final class FavoritesModel {
    private(set) var products: [Product]
    private(set) var ids: Set<String>
    private let repository: ProductRepository

    init(store: FavoriteStore, repository: ProductRepository) {
        self.repository = repository
        products = store.items.map { $0.toProduct() }
        ids = Set(store.items.map(\.productId))
        store.onChange = { [weak self] items in
            self?.products = items.map { $0.toProduct() }
            self?.ids = Set(items.map(\.productId))
        }
    }

    func toggle(_ product: Product) {
        Task { @MainActor in await repository.toggleFavorite(product) }
    }
}
