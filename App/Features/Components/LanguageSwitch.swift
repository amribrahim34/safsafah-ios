import SafsafahCore
import SwiftUI

/// Both languages side by side, so the current one is visible and either is one tap away.
struct LanguageSwitch: View {
    @Environment(LanguageState.self) private var language

    var body: some View {
        HStack(spacing: 0) {
            segment(.ar, "العربية")
            Color.dividerLine.frame(width: 1)
            segment(.en, "English")
        }
        .frame(height: 40)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.dividerLine, lineWidth: 1))
    }

    private func segment(_ lang: AppLanguage, _ label: String) -> some View {
        let selected = language.lang == lang
        return Button { language.lang = lang } label: {
            HStack(spacing: 6) {
                if selected { Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)) }
                Text(verbatim: label).font(.cairo(14, .bold))
            }
            .foregroundStyle(selected ? Color.white : Color.textPrimary)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(selected ? Color.brandPrimary : Color.clear)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}
