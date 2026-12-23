import Foundation

public struct DataEnvelope<T: Decodable>: Decodable {
    public let data: T
}

/// Laravel paginated collection: `{ "data": [...], "meta": {...} }`.
public struct Page<T: Decodable>: Decodable {
    public struct Meta: Decodable, Equatable {
        public let current_page: Int?
        public let last_page: Int?
        public let per_page: Int?
        public let total: Int?
    }

    public let data: [T]
    public let meta: Meta?

    private enum CodingKeys: String, CodingKey { case data, meta }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        data = try c.decodeIfPresent([T].self, forKey: .data) ?? []
        meta = try c.decodeIfPresent(Meta.self, forKey: .meta)
    }

    public var hasNextPage: Bool { (meta?.current_page ?? 1) < (meta?.last_page ?? 1) }
}
