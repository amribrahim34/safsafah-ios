import Observation
import SafsafahCore
import SwiftUI

enum Screen: String {
    case home, products, favorites, quiz, account, collaborate, routines, cart, checkout
    /// Not a real screen: product cards for CI screenshots.
    case cards
}

/// Where the shopper is: the tab, the page covering it, and which sheets are up.
@Observable
final class AppRouter {
    private(set) var screen: Screen
    /// The introduction is up until it is finished once.
    private(set) var showsOnboarding: Bool
    private let defaults: UserDefaults
    private static let onboardingSeen = "onboarding.seen"
    /// The open product page; it covers every screen.
    var productId: String?
    /// The open routine page; a product page covers it, and back returns here.
    var routineSlug: String?
    var cartOpen = false
    /// Set to open the sign-in sheet.
    var authReason: AuthReason?
    var shareTarget: ShareTarget?
    var chatOpen = false
    /// How far the header has slid up, from 0 down to minus its height.
    var headerOffset: CGFloat = 0

    /// `-screen <name>` picks the first screen (used by CI screenshots).
    init(defaults: UserDefaults = .standard) {
        screen = defaults.string(forKey: "screen").flatMap(Screen.init) ?? .home
        showsOnboarding = !defaults.bool(forKey: Self.onboardingSeen)
        self.defaults = defaults
    }

    func finishOnboarding(_ screen: Screen) {
        defaults.set(true, forKey: Self.onboardingSeen)
        showsOnboarding = false
        navigate(screen)
    }

    /// Goes to a screen, closing whatever covers it.
    func navigate(_ screen: Screen) {
        productId = nil
        routineSlug = nil
        cartOpen = false
        headerOffset = 0
        self.screen = screen
    }

    func openRoutine(_ routine: RoutineSummary) {
        let slug = routine.slug(AppLanguage.current() == .ar)
        guard !slug.isEmpty else { return }
        productId = nil
        routineSlug = slug
    }
}
