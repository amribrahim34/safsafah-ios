import Foundation
import Observation
import SafsafahCore

/// The home page's rows. Each fills in on its own; an error shows only when nothing at all arrived.
@Observable
final class HomeModel {
    private(set) var sections: [HomeSection] = []
    private(set) var newArrivals: [Product] = []
    private(set) var bestSellers: [Product] = []
    private(set) var categories: [SafsafahCore.Category] = []
    private(set) var brands: [Brand] = []
    private(set) var isLoading = false
    private(set) var error: String?
    private var loaded = false
    private var failure: Error?
    private var arrived = false

    private let repository: ProductRepository

    init(repository: ProductRepository) { self.repository = repository }

    @MainActor
    func loadOnce() async {
        if !loaded && !isLoading { await load() }
    }

    @MainActor
    func load() async {
        isLoading = true
        error = nil
        failure = nil
        arrived = false
        let repository = self.repository
        let tasks = [
            section({ try await repository.homeSections() }) { $0.sections = $1 },
            section({ try await repository.newArrivals() }) { $0.newArrivals = $1 },
            section({ try await repository.homeCategories() }) { $0.categories = $1 },
            section({ try await repository.homeBrands() }) { $0.brands = $1 },
            section({ try await repository.bestSellers() }) { $0.bestSellers = $1 },
        ]
        for task in tasks { await task.value }
        isLoading = false
        loaded = arrived
        if !arrived, let failure { error = userMessage(failure) }
    }

    @MainActor
    private func section<T>(
        _ load: @escaping () async throws -> T, _ apply: @escaping (HomeModel, T) -> Void
    ) -> Task<Void, Never> {
        Task { @MainActor in
            do {
                apply(self, try await load())
                self.arrived = true
            } catch {
                self.failure = error
            }
        }
    }
}

func userMessage(_ error: Error) -> String {
    ((error as? APIError) ?? .invalidResponse).userMessage
}
