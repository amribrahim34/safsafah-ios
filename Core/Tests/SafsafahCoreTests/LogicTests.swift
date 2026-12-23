import Foundation
import XCTest
@testable import SafsafahCore

private func freshDefaults() -> UserDefaults {
    let name = "tests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: name)!
    defaults.removePersistentDomain(forName: name)
    return defaults
}

private let mona = AuthUser(id: 1, name: "Mona", email: "m@gmail.com", mobile: "")

private let cartItem = CartItem(productId: "4", productNameAr: "", productNameEn: "", price: 1200, qty: 1,
                                imageUrl: "", brandAr: "", brandEn: "")

final class LinksTests: XCTestCase {
    func testWhatsappNumber() {
        XCTAssertEqual(ChatLinks.whatsappNumber("01012345678"), "201012345678")
        XCTAssertEqual(ChatLinks.whatsappNumber("+20 101 234 5678"), "201012345678")
        XCTAssertEqual(ChatLinks.whatsappNumber("00201012345678"), "201012345678")
        XCTAssertEqual(ChatLinks.whatsappNumber(nil), "")
    }

    func testWhatsappURL() {
        XCTAssertEqual(
            ChatLinks.whatsappURL(number: "01012345678", message: "Hello",
                                  pageURL: "https://safsafah.com/en/product/x", pageLabel: "Page link:"),
            "https://wa.me/201012345678?text=Hello%0A%0APage%20link%3A%20https%3A%2F%2Fsafsafah.com%2Fen%2Fproduct%2Fx"
        )
        XCTAssertEqual(ChatLinks.whatsappURL(number: "01012345678", message: " Hi ", pageURL: "", pageLabel: "Page link:"),
                       "https://wa.me/201012345678?text=Hi")
        XCTAssertNil(ChatLinks.whatsappURL(number: "123", message: "Hi", pageURL: "", pageLabel: ""))
        XCTAssertNil(ChatLinks.whatsappURL(number: nil, message: "Hi", pageURL: "", pageLabel: ""))
        XCTAssertTrue(ChatLinks.whatsappURL(number: "01012345678", message: "مرحبا", pageURL: "", pageLabel: "")!
            .hasSuffix("?text=%D9%85%D8%B1%D8%AD%D8%A8%D8%A7"))
    }

    func testMessenger() {
        XCTAssertEqual(ChatLinks.messengerHandle("https://www.facebook.com/safsafah"), "safsafah")
        XCTAssertEqual(ChatLinks.messengerHandle("facebook.com/safsafah/"), "safsafah")
        XCTAssertEqual(ChatLinks.messengerHandle("https://facebook.com/profile.php?id=1000123"), "1000123")
        XCTAssertEqual(ChatLinks.messengerHandle("https://facebook.com/people/Safsafah/615512345"), "615512345")
        XCTAssertEqual(ChatLinks.messengerHandle("https://facebook.com/p/Safsafah-615512345/"), "615512345")
        for bad in ["https://instagram.com/safsafah", "https://facebook.com/groups/", "", nil] {
            XCTAssertNil(ChatLinks.messengerHandle(bad))
        }
        XCTAssertEqual(ChatLinks.messengerURL("https://facebook.com/safsafah"), "https://m.me/safsafah")
        XCTAssertNil(ChatLinks.messengerURL("https://example.com/safsafah"))
    }

    func testShare() {
        let url = "https://safsafah.com/ar/product/x"
        let u = "https%3A%2F%2Fsafsafah.com%2Far%2Fproduct%2Fx"
        XCTAssertEqual(ShareLinks.href(.whatsapp, url: url, title: "Title"), "https://wa.me/?text=Title%0A\(u)")
        XCTAssertEqual(ShareLinks.href(.telegram, url: url, title: "Title"), "https://t.me/share/url?url=\(u)&text=Title")
        XCTAssertEqual(ShareLinks.href(.facebook, url: url, title: "Title"), "https://www.facebook.com/sharer/sharer.php?u=\(u)")
        XCTAssertEqual(ShareLinks.href(.x, url: url, title: "Title"), "https://twitter.com/intent/tweet?text=Title&url=\(u)")
        XCTAssertEqual(ShareLinks.href(.whatsapp, url: "https://a.b", title: ""), "https://wa.me/?text=https%3A%2F%2Fa.b")
        XCTAssertEqual(ShareLinks.plainText(url: "https://a.b", title: "Title"), "Title\nhttps://a.b")
        XCTAssertEqual(ShareLinks.plainText(url: "https://a.b", title: ""), "https://a.b")
    }

    func testPricesUseLatinDigits() {
        defer { AppLanguage.current = { .ar } }
        for language in [AppLanguage.ar, .en] {
            AppLanguage.current = { language }
            let price = formatPrice(1250)
            XCTAssertTrue(price.contains { ("0"..."9").contains($0) }, price)
            XCTAssertFalse(price.contains { ("٠"..."٩").contains($0) }, price)
            XCTAssertFalse(price.contains(".00"), price)
        }
    }

    func testCollaboratorForm() {
        XCTAssertEqual(Set(validateApplication([:]).keys), [.instagram])
        XCTAssertEqual(Set(validateApplication([.tiktok: "tiktok.com/x", .code: "a b"]).keys), [.tiktok, .code])
        XCTAssertTrue(validateApplication([.youtube: "https://youtube.com/@x", .code: "NOUR10"]).isEmpty)
    }

    func testPointsRules() {
        func info(balance: Int = 1500, value: Double = 0.1) -> PointsInfo {
            PointsInfo(balance: balance, balanceValue: 150, pointValue: value, pointsPerEgp: 1, minPointsToRedeem: 100)
        }
        XCTAssertEqual(info().redeemableFor(300), 1500)
        XCTAssertEqual(info().discountFor(1500), 150)
        XCTAssertEqual(info().redeemableFor(120), 1200)
        XCTAssertEqual(info(balance: 99).redeemableFor(300), 0)
        XCTAssertEqual(info().redeemableFor(9.99), 0)
        XCTAssertEqual(info(value: 0).redeemableFor(300), 0)
    }
}

final class RoutineTests: XCTestCase {
    private func step(_ position: Int, _ product: Int, _ period: String, _ frequency: String, inStock: Bool = true) -> String {
        #"{"position":\#(position),"period":"\#(period)","frequency":"\#(frequency)","waitMinutes":0,"product":{"id":\#(product),"price":100,"finalPrice":100,"inStock":\#(inStock)}}"#
    }

    func testGroupingAndTotals() throws {
        let steps = [step(1, 10, "both", "daily"), step(2, 11, "pm", "daily"), step(3, 12, "am", "daily", inStock: false),
                     step(4, 10, "pm", "daily"), step(5, 13, "pm", "weekly")]
        let json = #"{"id":5,"slugEn":"acne","slugAr":"الحبوب","previewImages":["a.jpg",null],"dosEn":["Use SPF"],"dontsEn":[" "],"faqsEn":[{"question":"How long?","answer":"4 weeks"},{"question":"","answer":"x"}],"steps":[\#(steps.joined(separator: ",")),{"position":6,"product":null}]}"#
        let routine = try JSONDecoder().decode(RoutineDTO.self, from: Data(json.utf8)).toDetail()
        XCTAssertEqual(routine.summary.slug(true), "الحبوب")
        XCTAssertEqual(routine.summary.previewImages, ["a.jpg"])
        XCTAssertEqual(routine.dos(true), ["Use SPF"])
        XCTAssertTrue(routine.donts(false).isEmpty)
        XCTAssertEqual(routine.faqs(false).count, 1)
        XCTAssertEqual(routine.steps.count, 5)
        XCTAssertEqual(routine.schedule.morning.map(\.position), [1, 3])
        XCTAssertEqual(routine.schedule.evening.map(\.position), [1, 2, 4])
        XCTAssertEqual(routine.schedule.extras.map(\.position), [5])
        XCTAssertEqual(routine.total, 400)
        let cart = purchasableProducts(routine.steps)
        XCTAssertEqual(cart.inStock.map(\.id), ["10", "11", "13"])
        XCTAssertEqual(cart.outOfStock.map(\.id), ["12"])
    }
}

final class StoreTests: XCTestCase {
    override func setUp() {
        Stub.status = 200
        Stub.log = []
        Stub.routes = [:]
        Stub.body = #"{"data":{}}"#
    }

    func testCart() {
        let defaults = freshDefaults()
        let cart = CartStore(defaults: defaults)
        cart.add(cartItem)
        cart.add(cartItem)
        XCTAssertEqual(cart.items.map(\.qty), [2])
        cart.setQty(productId: "4", 5)
        XCTAssertEqual(CartStore(defaults: defaults).items.map(\.qty), [5])
        cart.setQty(productId: "4", 0)
        XCTAssertTrue(cart.items.isEmpty)
    }

    func testFavoritesReplace() {
        let favorites = FavoriteStore(defaults: freshDefaults())
        favorites.add([Favorite(Product(id: "1", price: 10))])
        favorites.add([Favorite(Product(id: "1", price: 20))])
        XCTAssertEqual(favorites.items.map(\.price), [20])
        XCTAssertTrue(favorites.contains("1"))
        favorites.remove(productId: "1")
        XCTAssertFalse(favorites.contains("1"))
    }

    func testSessionPersistsAndEndsOn401() async {
        let defaults = freshDefaults()
        let session = SessionManager(defaults: defaults)
        session.save(token: "t", user: mona)
        XCTAssertEqual(SessionManager(defaults: defaults).state, AuthState(token: "t", user: mona))
        Stub.status = 401
        _ = try? await session.client(session: Stub.session()).cart()
        XCTAssertFalse(session.isLoggedIn)
    }

    private func repository(signedIn: Bool) -> (OrderRepository, SessionManager) {
        let session = SessionManager(defaults: freshDefaults())
        if signedIn { session.save(token: "t", user: mona) }
        Stub.routes = [
            "GET cart": #"{"data":{"items":[{"id":7,"productId":4,"quantity":2}]}}"#,
            "POST cart/promo-code": #"{"data":{"subtotal":"1200","discountAmount":120,"promoCode":"WHEEL-ABC234"}}"#,
            "POST orders": #"{"data":{"id":1}}"#,
            "POST orders/guest": #"{"order":{"id":2}}"#,
            "GET points": #"{"data":{"balance":1500}}"#,
        ]
        return (OrderRepository(api: session.client(session: Stub.session()), session: session), session)
    }

    private let info = CheckoutInfo(name: "Mona", mobile: "01000000000", address: "Cairo")

    func testSignedInOrderReplacesServerCart() async throws {
        let (orders, _) = repository(signedIn: true)
        let promo = try await orders.applyPromo(" WHEEL-ABC234 ", items: [cartItem])
        XCTAssertEqual(promo, PromoQuote(code: "WHEEL-ABC234", subtotal: 1200, discount: 120))
        _ = try await orders.placeOrder(info, items: [cartItem])
        XCTAssertEqual(Stub.log, [
            "GET cart", "DELETE cart/items/7", "POST cart/items", "POST cart/promo-code",
            "GET cart", "DELETE cart/items/7", "POST cart/items", "POST orders",
        ])
        Stub.log = []
        try await orders.removePromo()
        XCTAssertEqual(Stub.log, ["DELETE cart/promo-code"])
    }

    func testGuestOrderAndPoints() async throws {
        let (orders, session) = repository(signedIn: false)
        let order = try await orders.placeOrder(info, items: [cartItem])
        XCTAssertEqual(order.id, 2)
        XCTAssertEqual(Stub.log, ["POST orders/guest"])
        let none = try await orders.points()
        XCTAssertNil(none)
        session.save(token: "t", user: mona)
        let points = try await orders.points()
        XCTAssertEqual(points?.balance, 1500)
    }
}

/// Matching is not under test: product calls fail, which the quiz tolerates.
@MainActor
final class QuizTests: XCTestCase {
    private var drafts = QuizDraftStore(defaults: freshDefaults())
    private var session = SessionManager(defaults: freshDefaults())

    override func setUp() async throws {
        drafts = QuizDraftStore(defaults: freshDefaults())
        session = SessionManager(defaults: freshDefaults())
        Stub.status = 200
        Stub.log = []
        Stub.routes = [:]
        Stub.body = #"{"data":{"id":1}}"#
    }

    private func model() -> QuizModel {
        let api = session.client(session: Stub.session())
        return QuizModel(
            api: api, routines: RoutineRepository(api: api), drafts: drafts, session: session,
            filterOptions: { throw APIError.network }, matchProducts: { _ in throw APIError.network }
        )
    }

    private func wait() async throws { try await Task.sleep(nanoseconds: 400_000_000) }

    private var profileSaves: Int { Stub.log.filter { $0 == "POST beauty-profile" }.count }

    func testDraft() {
        let answers = QuizAnswers(skinTypeId: 3, concernIds: [1, 4], preferredIds: [9], avoidedIds: [12, 13], allergies: "fragrance")
        drafts.write(QuizDraft(answers, step: 2, finished: true))
        XCTAssertEqual(drafts.read(), QuizDraft(answers, step: 2, finished: true))
        drafts.write(QuizDraft(QuizAnswers(skinTypeId: 3), step: 1, finished: true))
        XCTAssertEqual(drafts.read()?.finished, false)
        drafts.clear()
        XCTAssertNil(drafts.read())
    }

    func testGuestAnswersAreKeptAndResultsReopen() async throws {
        let first = model()
        first.selectSkinType(3)
        first.toggleConcern(4)
        first.togglePreferred(9)
        XCTAssertEqual(drafts.read()?.answers.concernIds, [4])
        XCTAssertEqual(drafts.read()?.answers.preferredIds, [9])
        XCTAssertEqual(drafts.read()?.finished, false)
        first.finish()
        try await wait()
        XCTAssertTrue(first.state.showResults)
        XCTAssertEqual(profileSaves, 0)
        let reopened = model()
        XCTAssertTrue(reopened.state.showResults)
        XCTAssertEqual(reopened.state.answers.skinTypeId, 3)
        XCTAssertEqual(reopened.state.answers.concernIds, [4])
    }

    func testSigningInSendsOnceAndClears() async throws {
        let quiz = model()
        quiz.selectSkinType(3)
        quiz.toggleConcern(4)
        quiz.finish()
        try await wait()
        session.save(token: "t", user: mona)
        try await wait()
        XCTAssertEqual(profileSaves, 1)
        XCTAssertTrue(quiz.state.saved)
        XCTAssertNil(drafts.read())
    }

    func testSigningInMidQuizSendsNothing() async throws {
        let quiz = model()
        quiz.selectSkinType(3)
        try await wait()
        session.save(token: "t", user: mona)
        try await wait()
        XCTAssertEqual(profileSaves, 0)
        XCTAssertEqual(drafts.read()?.answers.skinTypeId, 3)
    }

    func testRetakeForgets() async throws {
        let quiz = model()
        quiz.selectSkinType(3)
        quiz.toggleConcern(4)
        quiz.finish()
        quiz.retake()
        try await wait()
        XCTAssertNil(drafts.read())
        XCTAssertFalse(quiz.state.showResults)
    }
}
