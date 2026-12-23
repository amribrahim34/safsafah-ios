import SafsafahCore
import SwiftUI

/// Pinch, pan and double-tap. At 1x drags are left to the pager.
struct ZoomableImage: View {
    let url: String
    let label: String
    @State private var scale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var startScale: CGFloat?
    @State private var startOffset: CGSize?

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            AsyncImage(url: URL(string: url)) { image in
                image.resizable().scaledToFit()
            } placeholder: {
                ProgressView().tint(.white)
            }
            .frame(width: size.width, height: size.height)
            .scaleEffect(scale)
            .offset(offset)
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                withAnimation {
                    scale = scale > 1 ? 1 : 2.5
                    offset = .zero
                }
            }
            .gesture(MagnifyGesture()
                .onChanged { value in
                    let start = startScale ?? scale
                    startScale = start
                    scale = min(max(start * value.magnification, 1), 5)
                    offset = clamp(offset, in: size)
                }
                .onEnded { _ in startScale = nil })
            .gesture(DragGesture()
                .onChanged { value in
                    let start = startOffset ?? offset
                    startOffset = start
                    offset = clamp(CGSize(width: start.width + value.translation.width,
                                          height: start.height + value.translation.height), in: size)
                }
                .onEnded { _ in startOffset = nil }, including: scale > 1 ? .all : .subviews)
        }
        .accessibilityLabel(label)
    }

    /// Keeps the zoomed picture from being dragged off the screen.
    private func clamp(_ raw: CGSize, in size: CGSize) -> CGSize {
        let maxX = size.width * (scale - 1) / 2
        let maxY = size.height * (scale - 1) / 2
        return CGSize(width: min(max(raw.width, -maxX), maxX), height: min(max(raw.height, -maxY), maxY))
    }
}
