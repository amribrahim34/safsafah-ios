import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

public struct AuthState: Equatable, Sendable {
    public var token: String?
    public var user: AuthUser?
    public var isLoggedIn: Bool { token != nil }
}

/// The signed-in session: the Sanctum token and a snapshot of the user, kept on the phone.
public final class SessionManager {
    private let defaults: UserDefaults
    private var observers: [(AuthState) -> Void] = []
    private static let tokenKey = "session.token"
    private static let userKey = "session.user"

    public init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    public var token: String? { defaults.string(forKey: Self.tokenKey) }
    public var isLoggedIn: Bool { token != nil }

    public var state: AuthState {
        guard let token else { return AuthState() }
        let user = defaults.data(forKey: Self.userKey).flatMap { try? JSONDecoder().decode(AuthUser.self, from: $0) }
        return AuthState(token: token, user: user)
    }

    /// Called after every sign-in and sign-out.
    public func observe(_ observer: @escaping (AuthState) -> Void) { observers.append(observer) }

    public func save(token: String, user: AuthUser) {
        defaults.set(try? JSONEncoder().encode(user), forKey: Self.userKey)
        defaults.set(token, forKey: Self.tokenKey)
        notify()
    }

    public func clear() {
        defaults.removeObject(forKey: Self.tokenKey)
        defaults.removeObject(forKey: Self.userKey)
        notify()
    }

    private func notify() {
        let state = state
        observers.forEach { $0(state) }
    }

    /// An API client that sends this session's token and ends it when the server rejects it.
    public func client(session: URLSession? = nil) -> APIClient {
        APIClient(session: session, token: { [weak self] in self?.token },
                  onUnauthorized: { [weak self] in self?.clear() })
    }
}
