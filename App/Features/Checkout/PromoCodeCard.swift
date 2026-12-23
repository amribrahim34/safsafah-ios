import SafsafahCore
import SwiftUI

struct PromoCodeCard: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @State private var code = ""

    private var store: CheckoutStore { app.checkout }
    private var state: CheckoutState { app.checkout.state }
    private var hasCode: Bool { !code.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        Card {
            CheckoutTitle(text: L("كود الخصم", "Promo code"))
            entry.padding(.top, 10)
            if let promo = state.promo {
                Button(L("إزالة الكود \(promo.code)", "Remove code \(promo.code)")) {
                    code = ""
                    store.removePromo()
                }
                .font(.cairo(14, .bold)).foregroundStyle(Color.errorRed)
                .disabled(state.isApplyingPromo || state.isPlacingOrder)
                .padding(.top, 10)
            }
            note.padding(.top, 10)
        }
        .onAppear { code = store.savedCode }
    }

    private var entry: some View {
        HStack(spacing: 8) {
            TextField(L("أدخلي الكود", "Enter code"), text: Binding(get: { code }, set: { code = $0.uppercased() }))
                .textInputAutocapitalization(.characters)
                .autocorrectionDisabled()
                .submitLabel(.done)
                .onSubmit { store.applyPromo(code) }
                .disabled(state.isApplyingPromo)
                .outlined(isError: state.promoError != nil)
            PrimaryButton(title: L("تطبيق", "Apply"), color: .brandAccent, height: 56,
                          isLoading: state.isApplyingPromo, isEnabled: hasCode) { store.applyPromo(code) }
                .frame(width: 104)
        }
    }

    @ViewBuilder private var note: some View {
        if let error = state.promoError {
            StatusBanner(text: error, style: .failure)
        } else if let promo = state.promo {
            StatusBanner(text: L("تم تطبيق الكود \(promo.code) · وفّرتِ \(Int(promo.discount)) ج.م",
                                 "Code \(promo.code) applied · You save EGP \(Int(promo.discount))"), style: .success)
        } else if app.user == nil {
            signInPrompt
        }
    }

    private var signInPrompt: some View {
        VStack(alignment: .leading, spacing: 4) {
            if state.promoNeedsLogin {
                StatusBanner(
                    text: L("أكواد الخصم للحسابات المسجلة. سجّلي الدخول وهنطبّق الكود \(code) تلقائياً.",
                            "Promo codes need an account. Sign in and we'll apply \(code.isEmpty ? "your code" : code) automatically."),
                    style: .warning
                )
            } else {
                Text(L("سجّلي الدخول لاستخدام كود الخصم ونقاطك.", "Sign in to use a promo code or your points."))
                    .font(.cairo(12)).foregroundStyle(Color.textSecondary)
            }
            Button(L("تسجيل الدخول", "Sign in")) { router.authReason = .promo }
                .font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
        }
    }
}
