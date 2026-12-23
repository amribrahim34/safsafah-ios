import SwiftUI

/// The full-width filled button: one look for every main action.
struct PrimaryButton: View {
    let title: String
    var icon: Image?
    var color = Color.brandPrimary
    var textColor = Color.white
    var height: CGFloat = 52
    var cornerRadius: CGFloat = 8
    var fontSize: CGFloat = 14
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView().tint(textColor)
                } else {
                    if let icon {
                        icon.renderingMode(.template).resizable().scaledToFit().frame(width: 20, height: 20)
                    }
                    Text(title).font(.cairo(fontSize, .bold)).lineLimit(1)
                }
            }
            // Disabled is grey, as on Android: fading the colored button made its text unreadable.
            .foregroundStyle(isEnabled ? textColor : Color.textPrimary.opacity(0.38))
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(isEnabled ? color : Color.textPrimary.opacity(0.12),
                        in: RoundedRectangle(cornerRadius: cornerRadius))
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
    }
}

/// A button only as wide as its text.
struct CapsuleButton: View {
    let title: String
    var color = Color.brandPrimary
    var textColor = Color.white
    var height: CGFloat = 40
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(.cairo(14, .bold)).foregroundStyle(textColor)
                .padding(.horizontal, 24)
                .frame(height: height)
                .background(color, in: Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// A 48-point icon button for headers and bars.
struct IconButton: View {
    let systemName: String
    let label: String
    var color = Color.ink
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName).font(.system(size: 20)).foregroundStyle(color)
                .frame(width: 48, height: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
