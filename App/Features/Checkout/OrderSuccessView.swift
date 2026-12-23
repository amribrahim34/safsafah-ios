import SafsafahCore
import SwiftUI

struct OrderSuccessView: View {
    let order: Order
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Image(systemName: "checkmark.circle.fill").font(.system(size: 90)).foregroundStyle(Color.brandPrimary)
            Text(L("تم الطلب بنجاح! شكرًا لتسوقك معنا.", "Ordered successfully! Thanks for shopping with us."))
                .font(.cairo(20, .bold)).foregroundStyle(Color.brandPrimary).padding(.top, 24)
            Text(L("سيصلك طلبك خلال 3-7 أيام عمل في جميع محافظات مصر.",
                   "Your order will arrive within 3-7 working days across Egypt."))
                .font(.cairo(16)).foregroundStyle(Color.textSecondary).padding(.top, 12)
            Text(L("طلب رقم \(order.id) · الإجمالي \(formatPrice(order.total))",
                   "Order #\(order.id) · Total \(formatPrice(order.total))"))
                .font(.cairo(16, .bold)).foregroundStyle(Color.textPrimary).padding(.top, 12)
            PrimaryButton(title: L("العودة للرئيسية", "Back to Home"), height: 40, action: onDone)
                .frame(width: 200)
                .padding(.top, 32)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
