import SafsafahCore
import SwiftUI

/// How far the cart is from free delivery.
struct FreeDeliveryBanner: View {
    let subtotal: Double
    private static let threshold = 2001.0

    private var isFree: Bool { deliveryFee(for: subtotal) == 0 }

    var body: some View {
        let remaining = formatPrice(Self.threshold - subtotal)
        VStack(spacing: 6) {
            Text(isFree ? L("مبروك! حصلتِ على توصيل مجاني 🎉", "Congrats! You got Free Delivery 🎉")
                        : L("أضيفي \(remaining) أخرى للحصول على توصيل مجاني!", "Add \(remaining) more for FREE Delivery!"))
                .font(.cairo(14, .medium)).foregroundStyle(Color.brandPrimary).multilineTextAlignment(.center)
                .frame(maxWidth: .infinity)
            if !isFree {
                ProgressView(value: min(max(subtotal / Self.threshold, 0), 1))
                    .tint(.brandAccent)
                    .background(Color.white)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.primaryLight)
    }
}

/// The totals under the cart and the button to checkout.
struct CartSummaryBar: View {
    let subtotal: Double
    let onCheckout: () -> Void

    var body: some View {
        let fee = deliveryFee(for: subtotal)
        let feeText = fee == 0 ? L("مجاني", "Free") : formatPrice(fee)
        VStack(spacing: 0) {
            Color.primaryLight.frame(height: 1)
            VStack(spacing: 0) {
                Text("\(L("المجموع الفرعي", "Subtotal")) \(formatPrice(subtotal))  ·  \(L("رسوم التوصيل", "Delivery Fee")) \(feeText)")
                    .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack {
                    Text(L("الإجمالي", "Total"))
                    Spacer()
                    Text(formatPrice(subtotal + fee))
                }
                .font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary)
                .padding(.vertical, 4)
                PrimaryButton(title: L("إتمام الشراء (الدفع عند الاستلام)", "Checkout (Cash on Delivery)"),
                              height: 44, fontSize: 15, action: onCheckout)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
}
