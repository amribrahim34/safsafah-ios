import Foundation

public struct CollaboratorCode: Equatable, Sendable {
    public let code: String
    public let discount: Double?
    public let isPercent, active: Bool
}

public struct CollaboratorStats: Equatable, Sendable {
    public let monthDeliveredOrders: Int
    public let monthEarned, balanceOwed, totalPaid: Double
    public let pendingOrders: Int
}

public struct CollaboratorProfile: Equatable, Sendable {
    /// PENDING, ACTIVE, SUSPENDED or REJECTED.
    public let status: String
    public let commissionRate: Double?
    public let promoCodes: [CollaboratorCode]
}

public struct Collaboration: Equatable, Sendable {
    /// nil when the shopper never applied.
    public let profile: CollaboratorProfile?
    public let stats: CollaboratorStats?
    public var canApply: Bool { profile == nil || profile?.status == "REJECTED" }
}

struct CollaboratorResponseDTO: Decodable {
    struct Code: Decodable {
        var code: String?
        var discount: Num?
        var isPercent, active: Bool?
    }
    struct Profile: Decodable {
        var id: Int
        var status: String?
        var commissionRate: Num?
        var promoCodes: [Code]?
    }
    struct Stats: Decodable {
        var monthDeliveredOrders, pendingOrders: Int?
        var monthEarned, balanceOwed, totalPaid: Num?
    }
    var data: Profile?
    var stats: Stats?

    func toModel() -> Collaboration {
        Collaboration(
            profile: data.map { data in
                CollaboratorProfile(
                    status: data.status ?? "PENDING",
                    commissionRate: data.commissionRate?.value,
                    promoCodes: (data.promoCodes ?? []).map {
                        CollaboratorCode(code: $0.code ?? "", discount: $0.discount?.value,
                                         isPercent: $0.isPercent ?? false, active: $0.active ?? false)
                    }
                )
            },
            stats: stats.map {
                CollaboratorStats(monthDeliveredOrders: $0.monthDeliveredOrders ?? 0,
                                  monthEarned: $0.monthEarned?.value ?? 0, balanceOwed: $0.balanceOwed?.value ?? 0,
                                  totalPaid: $0.totalPaid?.value ?? 0, pendingOrders: $0.pendingOrders ?? 0)
            }
        )
    }
}

public enum CollaboratorError: Error, Equatable {
    /// The account already has an application: reload it.
    case alreadyApplied
    case codeTaken
    case failed
}

public final class CollaboratorRepository {
    private let api: APIClient
    public init(api: APIClient) { self.api = api }

    public func profile() async throws -> Collaboration {
        try await api.get("../collaborator", as: CollaboratorResponseDTO.self).toModel()
    }

    public func apply(_ values: [ApplicationField: String]) async throws -> Collaboration {
        let names: [ApplicationField: String] = [
            .instagram: "instagram_url", .tiktok: "tiktok_url", .facebook: "facebook_url", .youtube: "youtube_url",
            .code: "requested_code", .method: "payout_method", .details: "payout_details",
        ]
        var body: [String: String] = [:]
        for (field, name) in names {
            if let value = values[field]?.nonBlank?.trimmed { body[name] = value }
        }
        var codeTaken = false
        let request = api.request("../collaborator/apply", method: "POST", body: try JSONEncoder().encode(body))
        do {
            let response = try await api.send(request, as: CollaboratorResponseDTO.self) { status, data in
                let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
                codeTaken = status == 422 && (json?["errors"] as? [String: Any])?["requested_code"] != nil
            }
            return response.toModel()
        } catch APIError.server(409, _) {
            throw CollaboratorError.alreadyApplied
        } catch {
            throw codeTaken ? CollaboratorError.codeTaken : .failed
        }
    }
}
