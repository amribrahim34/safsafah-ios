import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Sends events to PostHog's capture API, with no SDK. A lost event is not retried.
/// Only the account's numeric id identifies a shopper: never a name, email or phone.
public final class PostHogSink: AnalyticsSink {
    private let key: String
    private let endpoint: URL
    private let session: URLSession
    private let defaults: UserDefaults
    private static let idKey = "analytics.distinctId"

    /// Nil without a key, so builds that have none send nothing.
    public init?(key: String?, host: String?, session: URLSession = .shared, defaults: UserDefaults = .standard) {
        guard let key = key?.nonBlank?.trimmed,
              let base = URL(string: host?.nonBlank?.trimmed ?? "https://us.i.posthog.com") else { return nil }
        self.key = key
        endpoint = URL(string: "i/v0/e/", relativeTo: base.appendingPathComponent(""))!.absoluteURL
        self.session = session
        self.defaults = defaults
    }

    public func send(_ event: AnalyticsEvent) {
        session.dataTask(with: request(for: event)).resume()
    }

    public func identify(userId: Int) {
        let id = String(userId)
        let anonymous = distinctId
        guard anonymous != id else { return }
        defaults.set(id, forKey: Self.idKey)
        // Joins what was done before signing in to the account.
        send(AnalyticsEvent(name: "$identify", properties: ["$anon_distinct_id": .text(anonymous)]))
    }

    public func reset() { defaults.removeObject(forKey: Self.idKey) }

    private var distinctId: String {
        if let id = defaults.string(forKey: Self.idKey) { return id }
        let id = UUID().uuidString
        defaults.set(id, forKey: Self.idKey)
        return id
    }

    func request(for event: AnalyticsEvent) -> URLRequest {
        var properties = event.properties
        var name = event.name
        // PostHog's own name for a screen, so its screen reports work.
        if name == "screen_view" {
            name = "$screen"
            properties["$screen_name"] = properties["screen_name"]
        }
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONEncoder().encode(
            Body(api_key: key, event: name, distinct_id: distinctId, properties: properties))
        return request
    }

    private struct Body: Encodable {
        let api_key, event, distinct_id: String
        let properties: [String: AnalyticsValue]
    }
}
