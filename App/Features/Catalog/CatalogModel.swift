import Foundation
import Observation
import SafsafahCore

@Observable
final class CatalogModel {
    private static let pageSize = 20

    private(set) var products: [Product] = []
    private(set) var options = FilterOptions()
    private(set) var filters = CatalogFilters()
    private(set) var search = ""
    private(set) var isLoading = false
    private(set) var isLoadingMore = false
    private(set) var error: String?
    private(set) var total = 0
    /// The header's search icon was tapped: the field takes the keyboard.
    var focusSearch = false

    private let repository: ProductRepository
    private let session: SessionManager
    private var page = 1
    private var hasNextPage = false
    private var task: Task<Void, Never>?
    private var started = false

    init(repository: ProductRepository, session: SessionManager) {
        self.repository = repository
        self.session = session
    }

    @MainActor
    func appear() async {
        if !started {
            started = true
            load()
        }
        if options == FilterOptions() {
            if let loaded = try? await repository.filterOptions() { options = loaded }
        }
    }

    func showOnly(_ filters: CatalogFilters) {
        search = ""
        self.filters = filters
        load()
    }

    func apply(_ filters: CatalogFilters) {
        self.filters = filters
        load()
    }

    func setSearch(_ text: String) {
        guard text != search else { return }
        search = text
        load(debounce: true)
    }

    func clearAll() {
        search = ""
        apply(CatalogFilters())
    }

    func sessionChanged() {
        if !session.isLoggedIn { filters.recommended = false }
        if started { load() }
    }

    func load(debounce: Bool = false) {
        started = true
        task?.cancel()
        isLoading = true
        isLoadingMore = false
        error = nil
        task = Task { @MainActor in
            if debounce { try? await Task.sleep(for: .milliseconds(350)) }
            if Task.isCancelled { return }
            let query = makeQuery(page: 1)
            do {
                let result = try await repository.products(query)
                if Task.isCancelled { return }
                products = marked(result.products, query)
                page = 1
                hasNextPage = result.hasNextPage
                total = result.total
                isLoading = false
            } catch {
                if Task.isCancelled { return }
                products = []
                total = 0
                isLoading = false
                self.error = userMessage(error)
            }
        }
    }

    func loadMore() {
        guard !isLoading, !isLoadingMore, hasNextPage else { return }
        isLoadingMore = true
        task = Task { @MainActor in
            let next = page + 1
            let query = makeQuery(page: next)
            let result = try? await repository.products(query)
            if Task.isCancelled { return }
            if let result {
                let known = Set(products.map(\.id))
                products += marked(result.products, query).filter { !known.contains($0.id) }
                page = next
                hasNextPage = result.hasNextPage
            }
            isLoadingMore = false
        }
    }

    private func makeQuery(page: Int) -> ProductQuery {
        filters.toQuery(page: page, limit: Self.pageSize,
                        search: search.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private func marked(_ products: [Product], _ query: ProductQuery) -> [Product] {
        guard query.recommended, session.isLoggedIn else { return products }
        return products.map {
            var product = $0
            product.isRecommended = true
            return product
        }
    }
}
