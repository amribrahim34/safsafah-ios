import SafsafahCore
import SwiftUI

@main
struct SafsafahApp: App {
    @State private var language: LanguageState

    init() {
        let language = LanguageState()
        AppLanguage.current = { language.lang }
        _language = State(initialValue: language)
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .id(language.lang)
                .environment(language)
                .environment(\.layoutDirection, language.lang == .ar ? .rightToLeft : .leftToRight)
                .environment(\.locale, Locale(identifier: language.lang == .ar ? "ar@numbers=latn" : "en"))
                .preferredColorScheme(.light)
        }
    }
}
