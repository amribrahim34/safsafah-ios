import SafsafahCore
import SwiftUI

/// A card's cart control: the given "add" face, a spinner while adding, then a quantity stepper.
struct CartStepperControl<AddContent: View>: View {
    let qty: Int
    var isAdding = false
    let onChangeQty: (Int) -> Void
    var color = Color(red: 0x1A / 255, green: 0x80 / 255, blue: 0x77 / 255)
    var height: CGFloat = 32
    @ViewBuilder let addContent: AddContent

    var body: some View {
        ZStack {
            if isAdding {
                ProgressView().tint(.white)
                    .frame(minWidth: height)
                    .frame(height: height)
                    .background(color, in: RoundedRectangle(cornerRadius: 8))
                    .transition(.scale(scale: 0.85).combined(with: .opacity))
            } else if qty > 0 {
                HStack(spacing: 0) {
                    button(qty <= 1 ? "trash.fill" : "minus", L("إنقاص", "Decrease")) { onChangeQty(qty - 1) }
                    Text(verbatim: "\(qty)")
                        .font(.cairo(height >= 44 ? 16 : 13, .bold)).foregroundStyle(.white)
                        .frame(minWidth: 18)
                    button("plus", L("زيادة", "Increase")) { onChangeQty(qty + 1) }
                }
                .frame(height: height)
                .background(color, in: RoundedRectangle(cornerRadius: 8))
                .transition(.scale(scale: 0.85).combined(with: .opacity))
            } else {
                addContent.transition(.scale(scale: 0.85).combined(with: .opacity))
            }
        }
        .animation(.easeOut(duration: 0.16), value: qty > 0)
        .animation(.easeOut(duration: 0.16), value: isAdding)
    }

    private func button(_ icon: String, _ label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: height * 0.4, weight: .semibold)).foregroundStyle(.white)
                .frame(width: height, height: height)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
