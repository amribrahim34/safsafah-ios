import SafsafahCore
import SwiftUI

struct QuizIntro: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L("اعرف المنتجات المناسبة لبشرتك", "Find the right skincare for your skin"))
                .font(.cairo(24, .extraBold)).foregroundStyle(Color.ink)
            Text(L("3 أسئلة سريعة في حوالي 30 ثانية، وبعدها نرشح لك منتجات تناسب بشرتك.",
                   "Three quick questions, about 30 seconds. We'll match you with products that suit your skin."))
                .font(.cairo(16)).foregroundStyle(Color.textSecondary)
        }
        .padding(.bottom, 16)
    }
}

/// The three bars; earlier steps can be tapped to go back.
struct QuizProgress: View {
    let step: Int
    let onSelect: (Int) -> Void

    var body: some View {
        let names = [L("نوع البشرة", "Skin type"), L("المشاكل", "Concerns"), L("التفضيلات", "Preferences")]
        HStack(alignment: .top, spacing: 8) {
            ForEach(names.indices, id: \.self) { index in
                let reached = index <= step
                Button { if index < step { onSelect(index) } } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        RoundedRectangle(cornerRadius: 3).fill(reached ? Color.brandPrimary : .dividerLine)
                            .frame(height: 6)
                        Text(names[index])
                            .font(.cairo(11, index == step ? .bold : .regular))
                            .foregroundStyle(reached ? Color.ink : .textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 16)
    }
}

struct QuizStepTitle: View {
    let title: String
    let description: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.cairo(20, .bold)).foregroundStyle(Color.ink)
            Text(description).font(.cairo(14)).foregroundStyle(Color.textSecondary)
        }
        .padding(.bottom, 14)
    }
}
