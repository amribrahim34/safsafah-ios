import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public enum APIError: Error, Equatable {
    /// `message` is nil for 5xx: those bodies hold server internals.
    case server(status: Int, message: String?)
    case network
    case invalidResponse

    public var userMessage: String {
        let fallback = L("حدث خطأ، حاولي مرة أخرى.", "Something went wrong. Please try again.")
        switch self {
        case .server(_, let message): return message ?? fallback
        case .network:
            return L("تعذّر الاتصال. تأكدي من الإنترنت وحاولي مرة أخرى.",
                     "Network error. Check your connection and try again.")
        case .invalidResponse: return fallback
        }
    }
}

public final class APIClient {
    public static let baseURL = URL(string: "https://api.safsafah.com/api/app/")!

    private let session: URLSession
    private let token: () -> String?
    private let onUnauthorized: () -> Void

    public init(
        session: URLSession? = nil,
        token: @escaping () -> String? = { nil },
        onUnauthorized: @escaping () -> Void = {}
    ) {
        if let session {
            self.session = session
        } else {
            let config = URLSessionConfiguration.default
            config.timeoutIntervalForRequest = 30
            self.session = URLSession(configuration: config)
        }
        self.token = token
        self.onUnauthorized = onUnauthorized
    }

    /// `path` is relative to the base and may start with "../".
    public func request(
        _ path: String,
        method: String = "GET",
        query: [URLQueryItem] = [],
        body: Data? = nil
    ) -> URLRequest {
        var url = URL(string: path, relativeTo: Self.baseURL)!.absoluteURL
        if !query.isEmpty {
            var parts = URLComponents(url: url, resolvingAgainstBaseURL: false)!
            parts.queryItems = query
            // A literal "+" would reach Laravel as a space.
            parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
            url = parts.url!
        }
        var request = URLRequest(url: url)
        request.httpMethod = method
        request.httpBody = body
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if body != nil { request.setValue("application/json", forHTTPHeaderField: "Content-Type") }
        request.setValue(AppLanguage.current().rawValue, forHTTPHeaderField: "Accept-Language")
        if let token = token() { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        return request
    }

    /// `onFailure` sees the status and body of a rejected request.
    public func send<T: Decodable>(
        _ request: URLRequest, as type: T.Type = T.self, onFailure: ((Int, Data) -> Void)? = nil
    ) async throws -> T {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            throw APIError.network
        }
        guard let http = response as? HTTPURLResponse else { throw APIError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            onFailure?(http.statusCode, data)
            // Only a rejected *current* token ends the session.
            if http.statusCode == 401, let current = token(),
               request.value(forHTTPHeaderField: "Authorization") == "Bearer \(current)" {
                onUnauthorized()
            }
            throw APIError.server(
                status: http.statusCode,
                message: http.statusCode >= 500 ? nil : Self.message(from: data)
            )
        }
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIError.invalidResponse
        }
    }

    public func get<T: Decodable>(
        _ path: String, query: [URLQueryItem] = [], as type: T.Type = T.self
    ) async throws -> T {
        try await send(request(path, query: query))
    }

    public func post<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        try await send(request(path, method: "POST", body: try JSONEncoder().encode(body)))
    }

    public func post<T: Decodable>(_ path: String) async throws -> T {
        try await send(request(path, method: "POST"))
    }

    public func delete<T: Decodable>(_ path: String) async throws -> T {
        try await send(request(path, method: "DELETE"))
    }

    /// First field error, else `message`.
    static func message(from data: Data) -> String? {
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else { return nil }
        if let errors = json["errors"] as? [String: Any],
           let field = errors.keys.sorted().first,
           let first = (errors[field] as? [String])?.first {
            return first
        }
        let message = json["message"] as? String
        return message?.trimmingCharacters(in: .whitespaces).isEmpty == false ? message : nil
    }
}
