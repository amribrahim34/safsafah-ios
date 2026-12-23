import XCTest

/// Not checks of behavior: walks through the app and saves a picture of every screen, in both languages.
final class ScreenTourTests: UITestCase {
    private var language = "ar"

    func testTourInArabic() { tour("ar") }
    func testTourInEnglish() { tour("en") }

    private func tour(_ language: String) {
        self.language = language
        onboarding()
        shopping()
        ordering()
        account()
        quiz()
        routinesAndCollaborate()
    }

    private func word(_ arabic: String, _ english: String) -> String { language == "ar" ? arabic : english }
    private func shot(_ name: String) { capture("\(name)-\(language)") }
    private func open(_ screen: String) { launch(screen: screen, language: language) }

    private func onboarding() {
        launch(language: language, onboarding: true)
        for page in 1...4 {
            see(button(page < 4 ? word("التالي", "Next") : word("ابدئي اختبار البشرة", "Take the skin quiz")))
            shot("00-onboarding-\(page)")
            if page < 4 { tap(button(word("التالي", "Next"))) }
        }
    }

    private func shopping() {
        open("home")
        see(button(word("أضف للسلة", "Add to cart")))
        shot("01-home")
        tab("products")
        see(button(word("تصفية", "Filters")))
        shot("02-catalog")
        tap(button(word("تصفية", "Filters")))
        see(text(word("تصفية المنتجات", "Filter products")))
        shot("03-filters")

        open("home")
        tap(app.buttons["card.favorite"].firstMatch)
        tap(text(word("سيروم تجريبي", "Test Serum")))
        see(button(word("أضيفي للسلة", "Add to Cart")))
        shot("04-product")
        tap(button(word("أضيفي للسلة", "Add to Cart")))
        tap(button(word("في السلة · عرض السلة", "In cart · View cart")))
        shot("05-cart-drawer")
        tap(button(word("إغلاق", "Close")))
        tap(button(word("مشاركة", "Share")))
        shot("06-share")

        open("home")
        tap(app.buttons["card.favorite"].firstMatch)
        tap(app.buttons["header.favorites"])
        shot("07-favorites")
    }

    private func ordering() {
        open("home")
        tap(button(word("أضف للسلة", "Add to cart")))
        tab("cart")
        see(button(word("إتمام الشراء (الدفع عند الاستلام)", "Checkout (Cash on Delivery)")))
        shot("08-cart")
        tap(button(word("إتمام الشراء (الدفع عند الاستلام)", "Checkout (Cash on Delivery)")))
        see(button(word("تأكيد الطلب", "Place Order")))
        shot("09-checkout")
        tap(button(word("تأكيد الطلب", "Place Order")))
        shot("10-checkout-errors")
        type("Test Shopper", into: word("الاسم بالكامل", "Full name"))
        type("1 Test Street, Cairo", into: word("عنوان التوصيل", "Delivery Address"))
        type("01000000000", into: word("رقم الهاتف", "Phone Number"))
        tap(button(word("تأكيد الطلب", "Place Order")))
        see(button(word("العودة للرئيسية", "Back to Home")))
        shot("11-order-success")
    }

    private func account() {
        open("account")
        shot("12-account-guest")
        tap(button(word("تسجيل الدخول", "Sign in")))
        see(app.buttons["auth.submit"])
        shot("13-sign-in")
        tap(button(word("إنشاء حساب", "Create account")))
        shot("14-register")
        open("account")
        tap(button(word("تسجيل الدخول", "Sign in")))
        type("test@example.com", into: word("البريد الإلكتروني أو الموبايل", "Email or mobile"))
        let password = app.secureTextFields[word("كلمة المرور", "Password")]
        tap(password)
        password.typeText("secret")
        tap(app.buttons["auth.submit"])
        declineToSavePassword()
        see(text("Test Shopper"))
        shot("15-account-signed-in")
    }

    private func quiz() {
        open("quiz")
        see(button(word("بشرة جافة", "Dry Skin")))
        shot("16-quiz-skin")
        tap(button(word("بشرة جافة", "Dry Skin")))
        see(button(word("حب الشباب", "Acne")))
        shot("17-quiz-concerns")
        tap(button(word("حب الشباب", "Acne")))
        tap(button(word("التالي", "Next")))
        shot("18-quiz-ingredients")
        tap(button(word("اعرض نتيجتي", "See my results")))
        see(text(word("مختارة لبشرتك", "Picked for your skin")))
        shot("19-quiz-results")
    }

    private func routinesAndCollaborate() {
        open("routines")
        see(text(word("روتين تجريبي", "Test Routine")))
        shot("20-routines")
        tap(text(word("روتين تجريبي", "Test Routine")))
        see(button(word("أضف الروتين كله للسلة", "Add the whole routine")))
        shot("21-routine")
        open("collaborate")
        shot("22-collaborate")
    }
}
