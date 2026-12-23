import XCTest

final class ShoppingTests: UITestCase {
    func testAddFromHomeShowsInTheCart() {
        launch()
        tap(button("Add to cart"))
        tab("cart")
        see(text("Test Cleanser"))
        see(button("Checkout (Cash on Delivery)"))
        tap(button("Remove"))
        see(text("Your cart is currently empty."))
    }

    func testProductPageAddsAndOpensTheCart() {
        launch()
        tap(text("Test Serum"))
        see(text("Description"))
        tap(button("Add to Cart"))
        tap(button("In cart · View cart"))
        see(button("Checkout (Cash on Delivery)"))
    }

    func testFavoriteAppearsInFavorites() {
        launch()
        tap(app.buttons["card.favorite"].firstMatch)
        tap(app.buttons["header.favorites"])
        see(text("Test Cleanser"))
    }

    func testHeaderSlidesAwayOnScroll() {
        launch()
        let header = app.buttons["header.favorites"]
        see(header)
        app.swipeUp()
        XCTAssertLessThan(header.frame.minY, 0)
    }

    func testGuestOrder() {
        launch()
        tap(button("Order now"))
        type("Test Shopper", into: "Full name")
        type("1 Test Street, Cairo", into: "Delivery Address")
        type("01000000000", into: "Phone Number")
        tap(button("Place Order"))
        see(text("Ordered successfully! Thanks for shopping with us."))
        tap(button("Back to Home"))
        see(app.buttons["tab.home"])
    }

    func testEmptyCheckoutFormIsNotSent() {
        launch()
        tap(button("Order now"))
        tap(button("Place Order"))
        XCTAssertFalse(text("Ordered successfully! Thanks for shopping with us.").waitForExistence(timeout: 2))
    }

    func testArabicCart() {
        launch(language: "ar")
        tap(button("أضف للسلة"))
        tab("cart")
        see(text("غسول تجريبي"))
    }
}
