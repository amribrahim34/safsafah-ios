import SafsafahCore
import SwiftUI

/// The shopper's profile, the matching products and routines, and saving it.
struct QuizResultsView: View {
    let options: QuizOptions
    @Environment(AppModel.self) private var app

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            QuizProfileCard(options: options)
            Text(L("مختارة لبشرتك", "Picked for your skin"))
                .font(.cairo(20, .bold)).foregroundStyle(Color.ink)
                .padding(.top, 20).padding(.bottom, 10)
            QuizProductMatches()
            QuizRoutineMatches()
            Button(L("أعد الاختبار", "Retake the quiz")) { app.quiz.model.retake() }
                .font(.cairo(14, .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            QuizSavePrompt()
        }
    }
}

/// The dark summary of the answers.
private struct QuizProfileCard: View {
    let options: QuizOptions
    @Environment(AppModel.self) private var app

    private var isArabic: Bool { AppLanguage.current() == .ar }
    private var muted: Color { .white.opacity(0.75) }

    var body: some View {
        let answers = app.quiz.state.answers
        VStack(alignment: .leading, spacing: 0) {
            Text(L("نوع البشرة", "Skin type")).font(.cairo(12, .medium)).foregroundStyle(muted)
            Text(options.skinTypes.first { $0.id == answers.skinTypeId }?.name(isArabic) ?? "")
                .font(.cairo(28, .extraBold)).foregroundStyle(.white)
            Text(L("المشاكل", "Concerns")).font(.cairo(12, .medium)).foregroundStyle(muted).padding(.top, 12)
            FlowLayout {
                ForEach(options.concerns.filter { answers.concernIds.contains($0.id) }) { concern in
                    Pill(text: concern.name(isArabic), background: .white.opacity(0.15), color: .white)
                }
            }
            picked(L("أبحث عن", "Looking for"), answers.preferredIds)
            picked(L("أتجنب", "Avoiding"), answers.avoidedIds)
            if app.quiz.state.saved {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.circle.fill")
                    Text(L("تم الحفظ في ملفك", "Saved to your profile")).font(.cairo(14, .semiBold))
                }
                .foregroundStyle(Color.primaryLight)
                .padding(.top, 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.ink, in: RoundedRectangle(cornerRadius: 24))
    }

    @ViewBuilder private func picked(_ label: String, _ ids: Set<Int>) -> some View {
        if !ids.isEmpty {
            let names = options.ingredients.filter { ids.contains($0.id) }.map { $0.name(isArabic) }
            Text(verbatim: "\(label): \(names.joined(separator: "، "))")
                .font(.cairo(12)).foregroundStyle(.white).padding(.top, 10)
        }
    }
}
