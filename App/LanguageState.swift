import Observation
import SafsafahCore
import UIKit

@Observable
final class LanguageState {
    var lang: AppLanguage {
        didSet {
            UserDefaults.standard.set(lang.rawValue, forKey: "lang")
            applyDirection()
        }
    }

    init() {
        lang = UserDefaults.standard.string(forKey: "lang").flatMap(AppLanguage.init) ?? .ar
        applyDirection()
    }

    /// UIKit chrome (tab and navigation bars) ignores the SwiftUI layout direction.
    private func applyDirection() {
        UIView.appearance().semanticContentAttribute = lang == .ar ? .forceRightToLeft : .forceLeftToRight
    }
}
