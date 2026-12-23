import SwiftUI

extension Font {
    enum CairoWeight: String {
        case regular = "Regular", medium = "Medium", semiBold = "SemiBold", bold = "Bold", extraBold = "ExtraBold"
    }

    static func cairo(_ size: CGFloat, _ weight: CairoWeight = .regular) -> Font {
        .custom("Cairo-\(weight.rawValue)", size: size)
    }
}
