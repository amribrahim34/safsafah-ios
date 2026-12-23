import SafsafahCore
import SwiftUI

/// Back, next, and why next is not available yet.
struct QuizNavigationBar: View {
    @Environment(AppModel.self) private var app

    private var state: QuizState { app.quiz.state }
    private var model: QuizModel { app.quiz.model }

    private var hint: String? {
        if state.saveFailed {
            return L("تعذر حفظ ملفك. تحقق من الاتصال بالإنترنت وحاول مرة أخرى.",
                     "We couldn't save your profile. Check your connection and try again.")
        }
        if state.answers.canLeave(state.step) { return nil }
        return state.step == 0 ? L("اختر نوع بشرتك للمتابعة", "Choose your skin type to continue")
            : L("اختر مشكلة واحدة على الأقل للمتابعة", "Choose at least one concern to continue")
    }

    private var nextTitle: String {
        if state.saving { return L("جاري الحفظ...", "Saving...") }
        if state.step < quizSteps - 1 { return L("التالي", "Next") }
        return app.user != nil ? L("احفظ واعرض نتيجتي", "Save and see my results") : L("اعرض نتيجتي", "See my results")
    }

    var body: some View {
        VStack(spacing: 6) {
            if let hint {
                Text(hint).font(.cairo(12, .medium))
                    .foregroundStyle(state.saveFailed ? Color.errorRed : .textSecondary)
                    .multilineTextAlignment(.center).frame(maxWidth: .infinity)
            }
            HStack(spacing: 10) {
                if state.step > 0 { back }
                PrimaryButton(title: nextTitle, height: 48, cornerRadius: 24,
                              isEnabled: state.answers.canLeave(state.step) && !state.saving) {
                    if state.step < quizSteps - 1 { model.goToStep(state.step + 1) } else { model.finish() }
                }
            }
        }
        .padding(12)
        .background(Color.white.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private var back: some View {
        Button { model.goToStep(state.step - 1) } label: {
            Text(L("رجوع", "Back")).font(.cairo(14, .medium)).foregroundStyle(Color.brandPrimary)
                .padding(.horizontal, 24).frame(height: 48)
                .overlay(Capsule().stroke(Color.dividerLine, lineWidth: 1))
        }
    }
}
