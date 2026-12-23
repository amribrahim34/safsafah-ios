import Foundation

/// Prices the way the website writes them: whole pounds, digits 0-9 in Arabic too.
public func formatPrice(_ amount: Double) -> String {
    let formatter = NumberFormatter()
    formatter.locale = Locale(identifier: AppLanguage.current() == .ar ? "ar_EG@numbers=latn" : "en_EG@numbers=latn")
    formatter.numberStyle = .currency
    formatter.currencyCode = "EGP"
    formatter.minimumFractionDigits = 0
    formatter.maximumFractionDigits = 0
    return formatter.string(from: NSNumber(value: amount)) ?? String(Int(amount.rounded()))
}
