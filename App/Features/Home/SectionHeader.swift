import SwiftUI

/// A section's title with its "view all" action.
struct SectionHeader: View {
    let title: String
    let action: String
    let onAction: () -> Void

    var body: some View {
        HStack(spacing: 0) {
            Text(title).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: onAction) {
                Text(action).font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
                    .padding(.horizontal, 12).frame(minHeight: 40)
            }
        }
        .padding(.leading, 16)
        .padding(.trailing, 4)
        .padding(.top, 12)
        .padding(.bottom, 4)
    }
}
