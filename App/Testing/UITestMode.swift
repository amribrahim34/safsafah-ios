#if DEBUG
import Foundation
import SafsafahCore

/// UI tests launch with `-uitest YES`: the app starts empty and talks to `FakeServer`.
/// Debug builds only, so none of this ships.
enum UITestMode {
    static var isOn: Bool { UserDefaults.standard.bool(forKey: "uitest") }

    /// Forgets the cart, session and favorites left by the previous test. Launch arguments stay.
    static func startClean() {
        guard isOn, let app = Bundle.main.bundleIdentifier else { return }
        UserDefaults.standard.removePersistentDomain(forName: app)
    }
}
#endif
