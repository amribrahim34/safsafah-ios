import SwiftUI

/// A large answer card.
struct QuizChoice: View {
    let label: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.cairo(16, isSelected ? .bold : .medium))
                    .foregroundStyle(isSelected ? Color.ink : .textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if isSelected { Image(systemName: "checkmark").foregroundStyle(Color.brandPrimary) }
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56, maxHeight: .infinity)
            .background(isSelected ? Color.primaryLight : .white, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14)
                .strokeBorder(isSelected ? Color.brandPrimary : .dividerLine, lineWidth: isSelected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// A small tick chip for long lists; `fills` makes it share a row equally.
struct QuizChip: View {
    let label: String
    let isSelected: Bool
    var fills = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if isSelected { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
                Text(label).font(.cairo(14, fills ? .bold : .medium))
            }
            .foregroundStyle(isSelected ? Color.ink : .textPrimary)
            .padding(.horizontal, 12)
            .frame(maxWidth: fills ? .infinity : nil, minHeight: fills ? 44 : 32)
            .background(isSelected ? Color.primaryLight : .clear, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(isSelected ? Color.clear : .dividerLine, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
