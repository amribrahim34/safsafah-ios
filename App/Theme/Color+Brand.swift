import SwiftUI

// Generated from the Android Color.kt.
extension Color {
    private init(argb: UInt32) {
        self.init(.sRGB, red: Double((argb >> 16) & 0xFF) / 255, green: Double((argb >> 8) & 0xFF) / 255,
                  blue: Double(argb & 0xFF) / 255, opacity: Double(argb >> 24) / 255)
    }

    static let brandPrimary = Color(argb: 0xFF237971)
    static let primaryDark = Color(argb: 0xFF1C5F59)
    static let brandAccent = Color(argb: 0xFF28A69E)
    static let primaryLight = Color(argb: 0xFFEAF4F2)
    static let ink = Color(argb: 0xFF16302D)
    static let terracotta = Color(argb: 0xFFBD412E)
    static let discountRed = Color(argb: 0xFFDC2626)
    static let screenBackground = Color(argb: 0xFFFFFFFF)
    static let sectionBg = Color(argb: 0xFFFAFAFA)
    static let surfaceFill = Color(argb: 0xFFFFFFFF)
    static let textPrimary = Color(argb: 0xFF171717)
    static let textSecondary = Color(argb: 0xFF525252)
    static let dividerLine = Color(argb: 0xFFE5E5E5)
    static let errorRed = Color(argb: 0xFFD32F2F)
    static let heartColor = Color(argb: 0xFFEF4444)
    static let starColor = Color(argb: 0xFFF59E0B)
}
