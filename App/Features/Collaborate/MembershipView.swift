import SafsafahCore
import SwiftUI
import UIKit

/// What an applicant or member sees: status, codes and earnings.
struct MembershipView: View {
    let collaboration: Collaboration
    let justApplied: Bool
    @Environment(\.openURL) private var openURL

    var body: some View {
        let profile = collaboration.profile
        let title: String
        let body: String
        switch profile?.status {
        case "ACTIVE":
            title = L("أنت متعاون معنا", "You are a collaborator")
            body = L("شارك كودك واربح من كل طلب يتم تسليمه.", "Share your code and earn on every delivered order.")
        case "SUSPENDED":
            title = L("حسابك متوقف مؤقتاً", "Your account is paused")
            body = L("لا تُحتسب عمولة على الطلبات الجديدة أثناء التوقف. تواصل معنا لمعرفة المزيد.",
                     "New orders do not earn commission while it is paused. Contact us to know more.")
        default:
            title = justApplied ? L("استلمنا طلبك", "We received your application")
                : L("طلبك قيد المراجعة", "Your application is under review")
            body = L("عند الموافقة سيظهر هنا الكود الخاص بك ونسبة عمولتك.",
                     "Once you are approved, your code and commission appear here.")
        }
        return VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
                Text(body).font(.cairo(14)).foregroundStyle(Color.textPrimary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 20))

            ForEach(profile?.promoCodes ?? [], id: \.code) { CollaboratorCodeCard(code: $0) }

            if profile?.status != "PENDING" {
                if let rate = profile?.commissionRate {
                    Text(L("عمولتك: \(rate)% من كل طلب يتم تسليمه", "Your commission: \(rate)% of each delivered order"))
                        .font(.cairo(16)).foregroundStyle(Color.textPrimary)
                }
                if let stats = collaboration.stats {
                    figure(L("طلبات تم تسليمها هذا الشهر", "Delivered this month"), "\(stats.monthDeliveredOrders)")
                    figure(L("أرباح هذا الشهر", "Earned this month"), formatPrice(stats.monthEarned))
                    figure(L("في انتظار التحويل", "Waiting to be paid"), formatPrice(stats.balanceOwed))
                    figure(L("ما تم تحويله إليك", "Paid to you so far"), formatPrice(stats.totalPaid))
                    figure(L("طلبات في الطريق", "Orders on the way"), "\(stats.pendingOrders)")
                }
                Button {
                    if let url = URL(string: Site.url(Site.collaboratorDashboard)) { openURL(url) }
                } label: {
                    Text(L("الطلبات والتحويلات على الموقع", "Orders and payments on the website"))
                        .font(.cairo(14, .medium)).foregroundStyle(Color.brandPrimary)
                        .frame(maxWidth: .infinity).frame(height: 40)
                        .overlay(Capsule().stroke(Color.dividerLine, lineWidth: 1))
                }
            }
        }
        .padding(16)
    }

    private func figure(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.cairo(16)).foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value).font(.cairo(16, .bold)).foregroundStyle(Color.textPrimary)
        }
    }
}

private struct CollaboratorCodeCard: View {
    let code: CollaboratorCode

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 0) {
                Text(code.code).font(.cairo(22, .extraBold)).foregroundStyle(Color.brandPrimary)
                if let discount = code.discount {
                    Text(code.isPercent
                         ? L("خصم \(Int(discount))% لمتابعيك", "\(Int(discount))% off for your followers")
                         : L("خصم \(formatPrice(discount)) لمتابعيك", "\(formatPrice(discount)) off for your followers"))
                        .font(.cairo(12)).foregroundStyle(Color.textPrimary)
                }
                if !code.active {
                    Text(L("غير مفعّل", "Not active")).font(.cairo(14)).foregroundStyle(Color.discountRed)
                }
            }
            Spacer()
            Button(L("انسخ الكود", "Copy code")) { UIPasteboard.general.string = code.code }
                .font(.cairo(14, .bold))
        }
        .padding(16)
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.brandPrimary, lineWidth: 1))
    }
}
