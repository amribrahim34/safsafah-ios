import SafsafahCore
import SwiftUI

/// Two thumbs over 0...priceCeiling. An end left at its limit means "no limit".
private struct RangeSlider: View {
    @Binding var filters: CatalogFilters
    private let thumb: CGFloat = 20

    var body: some View {
        let low = min(max(filters.minPrice ?? 0, 0), priceCeiling)
        let high = min(max(filters.maxPrice ?? priceCeiling, low), priceCeiling)
        GeometryReader { geometry in
            let width = geometry.size.width - thumb
            let middle = geometry.size.height / 2
            ZStack {
                Capsule().fill(Color.primaryLight).frame(height: 4)
                Capsule().fill(Color.brandPrimary)
                    .frame(width: abs(x(high, width) - x(low, width)), height: 4)
                    .position(x: (x(low, width) + x(high, width)) / 2, y: middle)
                handle.position(x: x(low, width), y: middle)
                handle.position(x: x(high, width), y: middle)
            }
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { drag in
                let picked = value(drag.location.x, width)
                let start = value(drag.startLocation.x, width)
                if abs(start - low) < abs(start - high) {
                    let new = min(picked, high)
                    filters.minPrice = new > 0 ? new : nil
                } else {
                    let new = max(picked, low)
                    filters.maxPrice = new < priceCeiling ? new : nil
                }
            })
        }
        .environment(\.layoutDirection, .leftToRight)
        .frame(height: 32)
    }

    // Laid out left to right and mirrored by hand, so drag positions need no guessing.
    private var mirrored: Bool { AppLanguage.current() == .ar }

    private func x(_ value: Int, _ width: CGFloat) -> CGFloat {
        let fraction = CGFloat(value) / CGFloat(priceCeiling)
        return thumb / 2 + (mirrored ? 1 - fraction : fraction) * width
    }

    private func value(_ x: CGFloat, _ width: CGFloat) -> Int {
        let fraction = min(max((x - thumb / 2) / width, 0), 1)
        return Int((mirrored ? 1 - fraction : fraction) * CGFloat(priceCeiling))
    }

    private var handle: some View {
        Circle().fill(Color.brandPrimary).frame(width: thumb, height: thumb)
    }
}
