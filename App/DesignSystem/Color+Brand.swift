import SwiftUI

// Every color in the app is declared here; screens never build their own.
extension Color {
    init(hex: UInt32) { self.init(argb: 0xFF00_0000 | hex) }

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

    /// The teal of the cart stepper and "view cart".
    static let cartTeal = Color(hex: 0x1A8077)

    // Messages and highlights.
    static let successText = Color(hex: 0x1B6B47)
    static let successFill = Color(hex: 0xE7F6EE)
    static let warningText = Color(hex: 0x7A5200)
    static let warningFill = Color(hex: 0xFFF4DE)
    static let failureText = Color(hex: 0xB3261E)
    static let failureFill = Color(hex: 0xFDECEA)
    static let toastSuccess = Color(hex: 0x2E9E6A)
    static let toastError = Color(hex: 0xD35E4E)
    static let sand = Color(hex: 0xFAF7F2)
    static let sage = Color(hex: 0x8DA78A)
    static let mutedGray = Color(hex: 0x6B6B6B)

    // Brands of other services.
    static let whatsAppGreen = Color(hex: 0x25D366)
    static let messengerBlue = Color(hex: 0x0084FF)
    static let facebookBlue = Color(hex: 0x1877F2)
    static let telegramBlue = Color(hex: 0x27A7E7)
}
