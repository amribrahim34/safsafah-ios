import SwiftUI

/// A colored note under a form.
struct StatusBanner: View {
    enum Style {
        case success, warning, failure

        var colors: (text: Color, fill: Color) {
            switch self {
            case .success: return (.successText, .successFill)
            case .warning: return (.warningText, .warningFill)
            case .failure: return (.failureText, .failureFill)
            }
        }
    }

    let text: String
    let style: Style

    var body: some View {
        Text(text).font(.cairo(12, .medium)).foregroundStyle(style.colors.text)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(style.colors.fill, in: RoundedRectangle(cornerRadius: 8))
    }
}

/// "Something is missing or broke", with the one thing to do about it.
struct MessageWithAction: View {
    let message: String
    let action: String
    let onAction: () -> Void

    var body: some View {
        VStack(spacing: 12) {
            Text(message).font(.cairo(16)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
            CapsuleButton(title: action, action: onAction)
        }
        .padding(32)
        .frame(maxWidth: .infinity)
    }
}
