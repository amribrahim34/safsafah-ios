import Foundation

/// A promo code typed before signing in, kept until an order uses it.
public final class PendingPromoStore {
    private static let key = "checkout.pendingCode"
    private let defaults: UserDefaults

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var code: String {
        get { defaults.string(forKey: Self.key) ?? "" }
        set { defaults.set(newValue.isEmpty ? nil : newValue, forKey: Self.key) }
    }
}
