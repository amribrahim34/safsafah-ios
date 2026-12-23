import SafsafahCore
import SwiftUI

/// Who is signed in and their points, or an invitation to sign in.
struct AccountHeader: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router

    var body: some View {
        // Read so the header redraws after signing in or out.
        let user = app.user
        return VStack(alignment: .leading, spacing: 0) {
            if let user {
                Text(user.name.trimmingCharacters(in: .whitespaces).isEmpty ? L("حسابي", "My account") : user.name)
                    .font(.cairo(20, .bold)).foregroundStyle(Color.ink)
                if !user.email.isEmpty && !user.email.hasSuffix("@guest.safsafah.com") {
                    Text(user.email).font(.cairo(16)).foregroundStyle(Color.textSecondary)
                }
                if let points = app.checkout.state.points {
                    Text(L("نقاطك: \(points.balance) (قيمتها \(formatPrice(points.balanceValue)))",
                           "Your points: \(points.balance) (worth \(formatPrice(points.balanceValue)))"))
                        .font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary).padding(.top, 12)
                    if points.pointValue > 0 {
                        Text(L("بتكسبي نقاط على كل جنيه لما الطلب يوصلك، وتقدري تستخدميها في الدفع من \(points.minPointsToRedeem) نقطة.",
                               "You earn points on every EGP when an order is delivered, and can use them at checkout from \(points.minPointsToRedeem) points."))
                            .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                    }
                }
            } else {
                Text(L("أهلاً بك في صفصافة", "Welcome to Safsafah")).font(.cairo(20, .bold)).foregroundStyle(Color.ink)
                Text(L("سجّل الدخول لمتابعة طلباتك ومفضلتك.", "Sign in to keep your orders and favorites."))
                    .font(.cairo(16)).foregroundStyle(Color.textSecondary)
                CapsuleButton(title: L("تسجيل الدخول", "Sign in")) { router.authReason = .general }
                .padding(.top, 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.primaryLight)
    }
}
