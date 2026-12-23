import SafsafahCore

/// What each page of the introduction says, in the order shown.
enum OnboardingPage: CaseIterable {
    case welcome, quiz, routines, support

    var title: String {
        switch self {
        case .welcome: return L("أهلاً بيكي في صفصافة", "Welcome to Safsafah")
        case .quiz: return L("اعرفي اللي يناسب بشرتك", "Find what suits your skin")
        case .routines: return L("روتين جاهز، صبح وليل", "Ready routines, day and night")
        case .support: return L("محتاجة مساعدة؟ كلمينا", "Need help? Talk to us")
        }
    }

    var message: String {
        switch self {
        case .welcome:
            return L("منتجات العناية بالبشرة والشعر في مكان واحد. دوّري بالفئة أو الماركة، واحفظي اللي يعجبك في المفضلة.",
                     "Skin and hair care in one place. Browse by category or brand, and save what you like to your favorites.")
        case .quiz:
            return L("اختبار البشرة 3 أسئلة في حوالي 30 ثانية: نوع بشرتك، ومشاكلها، ومكونات تحبيها أو تتجنبيها. وبعدها نرشح لك المنتجات المناسبة.",
                     "The skin quiz is 3 questions, about 30 seconds: your skin type, your concerns, and ingredients you want or avoid. Then we recommend products that fit.")
        case .routines:
            return L("خطوات مرتبة، ومنتج لكل خطوة، وطريقة استخدامه. وتقدري تضيفي الروتين كله للسلة بضغطة واحدة.",
                     "Clear steps, a product for each one and how to use it. Add the whole routine to your cart in one tap.")
        case .support:
            return L("زرار الشات يوصلك لينا عشان تسألي عن أي منتج. والدفع كاش عند الاستلام، والتوصيل مجاني للطلبات الأكتر من 2000 ج.م.",
                     "The chat button reaches us with any product question. Pay cash on delivery, with free delivery on orders over EGP 2000.")
        }
    }
}
