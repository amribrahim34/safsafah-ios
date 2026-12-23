import SafsafahCore
import SwiftUI

private let collapsedChoices = 12

struct FilterGroup<Content: View>: View {
    let title: String
    let count: Int
    var startOpen = false
    @ViewBuilder let content: Content
    @State private var open: Bool?

    var body: some View {
        let isOpen = open ?? (startOpen || count > 0)
        VStack(alignment: .leading, spacing: 0) {
            Button { open = !isOpen } label: {
                HStack(spacing: 8) {
                    Text(title).font(.cairo(16, .bold)).foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if count > 0 {
                        Text(verbatim: "\(count)").font(.cairo(11, .bold)).foregroundStyle(.white)
                            .frame(minWidth: 16, minHeight: 16).padding(.horizontal, 4)
                            .background(Color.brandPrimary, in: Capsule())
                    }
                    Image(systemName: isOpen ? "chevron.up" : "chevron.down").foregroundStyle(Color.textSecondary)
                }
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if isOpen {
                VStack(alignment: .leading, spacing: 0) { content }.padding(.bottom, 8)
            }
            Color.dividerLine.frame(height: 1)
        }
    }
}

struct CheckRow: View {
    let label: String
    let checked: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 12) {
                Image(systemName: checked ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20))
                    .foregroundStyle(checked ? Color.brandPrimary : Color.textSecondary)
                Text(label).font(.cairo(14)).foregroundStyle(Color.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(checked ? .isSelected : [])
    }
}

struct ChoiceChips: View {
    let choices: [(Int, String)]
    @Binding var selected: Set<Int>
    var collapse = false
    @State private var expanded = false

    var body: some View {
        // Collapsed, the chosen ones come first so they stay visible.
        let short = collapse && !expanded && choices.count > collapsedChoices
        let shown = short
            ? Array((choices.filter { selected.contains($0.0) } + choices.filter { !selected.contains($0.0) })
                .prefix(collapsedChoices))
            : choices
        VStack(alignment: .leading, spacing: 4) {
            FlowLayout {
                ForEach(shown, id: \.0) { id, label in
                    let on = selected.contains(id)
                    Button { selected.formSymmetricDifference([id]) } label: {
                        HStack(spacing: 6) {
                            if on { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
                            Text(label).font(.cairo(14, .medium))
                        }
                        .foregroundStyle(on ? Color.white : Color.textPrimary)
                        .padding(.horizontal, 12).frame(minHeight: 32)
                        .background(on ? Color.brandPrimary : Color.clear, in: RoundedRectangle(cornerRadius: 8))
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(on ? Color.clear : Color.dividerLine, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 4)
            if collapse && choices.count > collapsedChoices {
                Button(expanded ? L("عرض أقل", "Show less")
                                : L("عرض الكل (\(choices.count))", "Show all (\(choices.count))")) {
                    expanded.toggle()
                }
                .font(.cairo(14, .medium))
            }
        }
    }
}
