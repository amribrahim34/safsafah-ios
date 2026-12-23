import SafsafahCore
import SwiftUI

/// Guests are asked to sign in to keep the profile; members see how saving went.
struct QuizSavePrompt: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router

    var body: some View {
        if app.user == nil {
            guest
        } else if app.quiz.state.saving {
            Text(L("جاري حفظ ملفك...", "Saving your profile..."))
                .font(.cairo(14)).foregroundStyle(Color.textSecondary).frame(maxWidth: .infinity)
        } else if app.quiz.state.saveFailed {
            Text(L("تعذر حفظ ملفك. تحقق من الاتصال وحاول مرة أخرى.",
                   "We couldn't save your profile. Check your connection and try again."))
                .font(.cairo(12)).foregroundStyle(Color.errorRed)
            CapsuleButton(title: L("إعادة حفظ الملف", "Save again")) { app.quiz.model.finish() }
        }
    }

    private var guest: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L("احفظ ملف بشرتك", "Keep your skin profile")).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
            Text(L("إجاباتك محفوظة على هذا الهاتف. سجّل الدخول أو أنشئ حسابًا لتُحفظ في ملفك وتحصل على ترشيحات أدق.",
                   "Your answers are saved on this phone. Sign in or create an account to keep them in your profile and get better matches."))
                .font(.cairo(14)).foregroundStyle(Color.textSecondary)
            PrimaryButton(title: L("سجّل الدخول أو أنشئ حسابًا", "Sign in or create an account"),
                          height: 48, cornerRadius: 12) { router.authReason = .saveQuiz }
                .padding(.top, 6)
        }
        .padding(16)
        .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 20))
    }
}
