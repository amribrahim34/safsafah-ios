import SafsafahCore
import SwiftUI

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

struct AuthSheet: View {
    let reason: AuthReason
    @Environment(AppModel.self) private var app
    @Environment(ToastState.self) private var toast
    @Environment(\.dismiss) private var dismiss
    @State private var isLogin = true
    @State private var name = ""
    @State private var identifier = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var password = ""
    @State private var error: String?
    @State private var isSubmitting = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                Text(reason.icon).font(.system(size: 30))
                    .frame(width: 64, height: 64)
                    .background(Color.primaryLight, in: Circle())
                Text(reason.title).font(.cairo(20, .extraBold)).foregroundStyle(Color.ink).padding(.top, 12)
                Text(reason.subtitle).font(.cairo(14)).foregroundStyle(Color.textSecondary).padding(.top, 6)

                HStack(spacing: 4) {
                    tab(L("تسجيل الدخول", "Sign in"), login: true)
                    tab(L("إنشاء حساب", "Create account"), login: false)
                }
                .padding(4)
                .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 14))
                .padding(.top, 20)

                VStack(spacing: 10) {
                    if isLogin {
                        field(L("البريد الإلكتروني أو الموبايل", "Email or mobile"), $identifier)
                            .textContentType(.username)
                            .keyboardType(.emailAddress)
                    } else {
                        field(L("الاسم", "Full name"), $name).textContentType(.name)
                        field(L("البريد الإلكتروني", "Email"), $email)
                            .textContentType(.emailAddress).keyboardType(.emailAddress)
                        field(L("رقم الموبايل", "Mobile number"), $phone)
                            .textContentType(.telephoneNumber).keyboardType(.phonePad)
                    }
                    SecureField(L("كلمة المرور", "Password"), text: $password)
                        .textContentType(isLogin ? .password : .newPassword)
                        .modifier(Outlined())
                }
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.top, 16)

                if let error {
                    Text(error).font(.cairo(12)).foregroundStyle(Color.errorRed).padding(.top, 10)
                }

                Button(action: submit) {
                    Group {
                        if isSubmitting {
                            ProgressView().tint(.white)
                        } else {
                            Text(isLogin ? L("تسجيل الدخول", "Sign in") : L("إنشاء حساب", "Create account"))
                                .font(.cairo(16, .bold))
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 52)
                    .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 14))
                }
                .disabled(isSubmitting)
                .padding(.top, 18)

                Button(L("ليس الآن", "Not now")) { dismiss() }
                    .font(.cairo(14, .semiBold)).foregroundStyle(Color.textSecondary)
                    .padding(.top, 8)
            }
            .multilineTextAlignment(.center)
            .padding(.horizontal, 24)
            .padding(.top, 24)
            .padding(.bottom, 16)
        }
        .background(Color.white)
    }

    private func tab(_ label: String, login: Bool) -> some View {
        let selected = isLogin == login
        return Button {
            isLogin = login
            error = nil
        } label: {
            Text(label)
                .font(.cairo(14, selected ? .bold : .medium))
                .foregroundStyle(selected ? Color.primaryDark : Color.textSecondary)
                .frame(maxWidth: .infinity).frame(height: 40)
                .background(selected ? Color.white : .clear, in: RoundedRectangle(cornerRadius: 11))
        }
        .buttonStyle(.plain)
    }

    private func field(_ label: String, _ text: Binding<String>) -> some View {
        TextField(label, text: text).modifier(Outlined())
    }

    private struct Outlined: ViewModifier {
        func body(content: Content) -> some View {
            content.font(.cairo(16))
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 16).frame(height: 56)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gray, lineWidth: 1))
        }
    }

    private func submit() {
        let problem = isLogin
            ? loginProblem(identifier: identifier, password: password)
            : registerProblem(name: name, email: email, phone: phone, password: password)
        if let problem {
            error = problem
            return
        }
        isSubmitting = true
        error = nil
        Task { @MainActor in
            do {
                if isLogin {
                    try await app.auth.login(identifier: identifier, password: password)
                } else {
                    try await app.auth.register(name: name, email: email, phone: phone, password: password)
                }
                toast.show(reason == .saveQuiz
                    ? L("تم تسجيل الدخول، وجارٍ حفظ ملف بشرتك", "Signed in, saving your skin profile")
                    : L("تم تسجيل الدخول", "Signed in"))
                // The shopper is right where they were.
                dismiss()
            } catch let problem {
                error = userMessage(problem)
                isSubmitting = false
            }
        }
    }
}
