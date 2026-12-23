import SafsafahCore
import SwiftUI

@main
struct SafsafahApp: App {
    @State private var language: LanguageState
    @State private var app: AppModel

    init() {
        #if DEBUG
        UITestMode.startClean()
        #endif
        let language = LanguageState()
        AppLanguage.current = { language.lang }
        _language = State(initialValue: language)
        _app = State(initialValue: AppModel())
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .id(language.lang)
                .environment(language)
                .environment(app)
                .environment(app.router)
                .environment(app.cart)
                .environment(app.favorites)
                .environment(app.toast)
                .environment(\.layoutDirection, language.lang == .ar ? .rightToLeft : .leftToRight)
                .environment(\.locale, Locale(identifier: language.lang == .ar ? "ar@numbers=latn" : "en"))
                .preferredColorScheme(.light)
        }
    }
}
