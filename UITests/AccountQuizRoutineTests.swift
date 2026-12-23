import XCTest

final class AccountQuizRoutineTests: UITestCase {
    func testSignInAndOut() {
        launch(screen: "account")
        tap(button("Sign in"))
        type("test@example.com", into: "Email or mobile")
        tap(app.secureTextFields["Password"])
        app.secureTextFields["Password"].typeText("secret")
        tap(app.buttons["auth.submit"])
        declineToSavePassword()
        see(text("Test Shopper"))
        tap(button("Log out"))
        tab("account")
        see(text("Welcome to Safsafah"))
    }

    func testQuizShowsMatches() {
        launch(screen: "quiz")
        tap(button("Dry Skin"))
        tap(button("Acne"))
        tap(button("Next"))
        tap(button("See my results"))
        see(text("Picked for your skin"))
        see(text("Test Cleanser"))
    }

    func testAddWholeRoutine() {
        launch(screen: "routines")
        tap(text("Test Routine"))
        tap(button("Add the whole routine"))
        tap(button("In your cart, view cart"))
        see(button("Checkout (Cash on Delivery)"))
    }
}
