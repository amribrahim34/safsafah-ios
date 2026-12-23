import XCTest

final class OnboardingTests: UITestCase {
    func testPagesLeadToTheQuiz() {
        launch(onboarding: true)
        see(text("Welcome to Safsafah"))
        for _ in 1...3 { tap(button("Next")) }
        tap(button("Take the skin quiz"))
        see(button("Dry Skin"))
    }

    func testSkipOpensTheShop() {
        launch(onboarding: true)
        tap(button("Skip"))
        see(app.buttons["tab.home"])
    }
}
