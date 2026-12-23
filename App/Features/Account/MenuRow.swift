import SwiftUI

struct MenuIcon: View {
    let image: Image

    var body: some View {
        image.renderingMode(.template).resizable().scaledToFit().frame(width: 22, height: 22)
            .foregroundStyle(Color.brandPrimary)
    }
}

/// A tappable line of the account menu, with its divider.
struct MenuRow: View {
    let label: String
    let image: Image
    let action: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 16) {
                    MenuIcon(image: image)
                    Text(label).font(.cairo(16, .medium)).foregroundStyle(Color.textPrimary)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 20)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Color.dividerLine.frame(height: 1)
        }
    }
}
