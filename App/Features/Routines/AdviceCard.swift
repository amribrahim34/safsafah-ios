import SwiftUI

/// The "do" or "don't" list.
struct AdviceCard: View {
    let title: String
    let lines: [String]
    let isGood: Bool

    var body: some View {
        let color: Color = isGood ? .successText : .failureText
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.cairo(16, .extraBold)).foregroundStyle(color).padding(.bottom, 8)
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: isGood ? "checkmark" : "xmark").font(.system(size: 14, weight: .bold))
                        .foregroundStyle(color).padding(.top, 4)
                    Text(line).font(.cairo(14)).foregroundStyle(Color.textPrimary)
                }
                .padding(.vertical, 3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(isGood ? Color.successFill : .failureFill, in: RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 16).padding(.vertical, 6)
    }
}
