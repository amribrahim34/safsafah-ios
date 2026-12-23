import SwiftUI

/// The white raised card used by forms and summaries.
struct Card<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.surfaceFill, in: RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
    }
}

/// A question that opens to show its answer.
struct FaqRow: View {
    let question: String
    let answer: String
    @State private var isOpen = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation { isOpen.toggle() }
            } label: {
                HStack {
                    Text(question).font(.cairo(16, .bold)).foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").foregroundStyle(Color.brandPrimary)
                }
                .padding(.vertical, 8)
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if isOpen {
                Text(answer).font(.cairo(16)).foregroundStyle(Color.textSecondary).padding(.bottom, 12)
            }
            Color.dividerLine.frame(height: 1)
        }
    }
}

/// A picture from the web, fitted inside whatever frame it is given.
struct RemoteImage: View {
    let url: String

    var body: some View {
        AsyncImage(url: URL(string: url)) { image in
            image.resizable().scaledToFit()
        } placeholder: {
            Color.clear
        }
    }
}
