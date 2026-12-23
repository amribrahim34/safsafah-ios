import Foundation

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
