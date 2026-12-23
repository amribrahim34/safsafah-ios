import SafsafahCore
import SwiftUI

/// The bold heading used on every checkout card.
struct CheckoutTitle: View {
    let text: String

    var body: some View {
        Text(text).font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary)
    }
}

struct OrderSummaryCard: View {
    let totals: CheckoutTotals
    let promoCode: String?

    var body: some View {
        Card {
            CheckoutTitle(text: L("ملخص الدفع", "Payment Summary"))
            line(L("المجموع الفرعي", "Subtotal"), formatPrice(totals.subtotal)).padding(.top, 12)
            line(L("رسوم التوصيل", "Delivery Fee"), totals.freeShipping ? L("مجاني", "Free") : formatPrice(totals.shipping),
                 totals.freeShipping ? .brandPrimary : .textPrimary).padding(.top, 8)
            if let promoCode {
                discount(L("خصم \(promoCode)", "Discount \(promoCode)"), totals.promoDiscount)
            }
            if totals.pointsDiscount > 0 {
                discount(L("خصم النقاط", "Points discount"), totals.pointsDiscount)
            }
            Color.primaryLight.frame(height: 1).padding(.vertical, 12)
            HStack {
                Text(L("الإجمالي", "Total")).foregroundStyle(Color.textPrimary)
                Spacer()
                Text(formatPrice(totals.total)).foregroundStyle(Color.brandPrimary)
            }
            .font(.cairo(16, .bold))
        }
    }

    /// The left-to-right mark keeps the minus sign in front of the number in Arabic.
    private func discount(_ label: String, _ amount: Double) -> some View {
        line(label, "\u{200E}-" + formatPrice(amount), .brandPrimary).padding(.top, 8)
    }

    private func line(_ label: String, _ value: String, _ color: Color = .textPrimary) -> some View {
        HStack {
            Text(label).foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value).foregroundStyle(color)
        }
        .font(.cairo(14, .medium))
    }
}

struct PointsCard: View {
    let redeemable: Int
    @Environment(AppModel.self) private var app

    var body: some View {
        if app.user != nil, let points = app.checkout.state.points, points.balance > 0, points.pointValue > 0 {
            Card {
                CheckoutTitle(text: L("نقاطك: \(points.balance)", "Your points: \(points.balance)"))
                    .padding(.bottom, 8)
                if redeemable > 0 {
                    toggle(points)
                } else {
                    Text(L("تقدري تستخدمي النقاط من \(points.minPointsToRedeem) نقطة.",
                           "Points can be used from \(points.minPointsToRedeem) points."))
                        .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                }
            }
        }
    }

    private func toggle(_ points: PointsInfo) -> some View {
        let amount = formatPrice(points.discountFor(redeemable))
        return Button { app.checkout.toggleUsePoints() } label: {
            HStack(spacing: 12) {
                Image(systemName: app.checkout.state.usePoints ? "checkmark.square.fill" : "square")
                    .font(.system(size: 20)).foregroundStyle(Color.brandPrimary)
                Text(L("استخدمي \(redeemable) نقطة واخصمي \(amount)", "Use \(redeemable) points for \(amount) off"))
                    .font(.cairo(14)).foregroundStyle(Color.textPrimary)
            }
        }
        .buttonStyle(.plain)
    }
}

struct CashOnDeliveryCard: View {
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "info.circle.fill").font(.system(size: 22)).foregroundStyle(Color.brandPrimary)
            VStack(alignment: .leading, spacing: 0) {
                Text(L("الدفع عند الاستلام", "Cash on Delivery")).font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
                Text(L("الدفع نقداً عند استلام الشحنة أمام منزلك.", "Pay cash when the order is delivered to your doorstep."))
                    .font(.cairo(14)).foregroundStyle(Color.brandPrimary.opacity(0.8))
            }
            Spacer(minLength: 0)
        }
        .padding(16)
        .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 12))
    }
}
