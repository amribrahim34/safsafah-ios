import SafsafahCore

/// Why the sign-in sheet was opened; it says so.
enum AuthReason: String, Identifiable {
    case general, saveQuiz, promo, collaborate

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .general: return "👋"
        case .saveQuiz: return "✨"
        case .promo: return "🎟️"
        case .collaborate: return "🤝"
        }
    }

    var title: String {
        switch self {
        case .general: return L("أهلاً بك في صفصافة", "Welcome to Safsafah")
        case .saveQuiz: return L("احفظ ملف بشرتك", "Save your skin profile")
        case .promo: return L("سجّل الدخول لاستخدام الكود", "Sign in to use your code")
        case .collaborate: return L("سجّل الدخول لتقديم طلبك", "Sign in to apply")
        }
    }

    var subtitle: String {
        switch self {
        case .general:
            return L("سجّل الدخول أو أنشئ حسابًا لمتابعة طلباتك ومفضلتك ونقاطك.",
                     "Sign in or create an account to keep your orders, favorites and points.")
        case .saveQuiz:
            return L("إجاباتك محفوظة على هذا الهاتف. سجّل الدخول أو أنشئ حسابًا وسنحفظها في ملفك ونرشح لك منتجات تناسبك.",
                     "Your answers are safe on this phone. Sign in or create an account and we'll save them to your profile and recommend products for you.")
        case .promo:
            return L("أكواد الخصم والنقاط للحسابات المسجلة. بعد الدخول سنطبّق الكود تلقائيًا.",
                     "Promo codes and points need an account. We'll apply your code as soon as you're in.")
        case .collaborate:
            return L("الانضمام لبرنامج التعاون يتم من خلال حسابك.",
                     "Joining the collaboration programme is done through your account.")
        }
    }
}
