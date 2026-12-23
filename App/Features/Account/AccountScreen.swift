import SafsafahCore
import SwiftUI

struct AccountScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(FavoritesModel.self) private var favorites
    @Environment(\.openURL) private var openURL

    var body: some View {
        ChromeScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                row(L("المفضلة", "Favorites"), Image(systemName: "heart")) { router.navigate(.favorites) }
                row(L("اختبار البشرة", "Skin quiz"), Image(systemName: "face.smiling")) { router.navigate(.quiz) }
                row(L("روتينات العناية", "Care routines"), Image(systemName: "calendar")) { router.navigate(.routines) }
                row(L("انضم لبرنامج التعاون", "Join as a collaborator"), Image(systemName: "star.fill")) {
                    router.navigate(.collaborate)
                }
                groupLabel(L("مساعدة ومعلومات", "Help & info"))
                page(L("سياسة الشحن", "Shipping policy"), Image("ic_truck"), Site.shipping)
                page(L("سياسة الإرجاع", "Refund policy"), Image("ic_return"), Site.refund)
                page(L("كيف نختار مورّدينا", "How we choose our suppliers"), Image("ic_check_circle"), Site.sourcing)
                page(L("سياسة الخصوصية", "Privacy policy"), Image(systemName: "lock.fill"), Site.privacy)
                page(L("المدونة", "Blog"), Image(systemName: "list.bullet"), Site.blog)
                page(L("من نحن", "About us"), Image(systemName: "info.circle.fill"), Site.about)
                page(L("تواصل معنا", "Contact us"), Image(systemName: "envelope.fill"), Site.contact)
                HStack(spacing: 16) {
                    icon(Image("ic_globe"))
                    Text(L("اللغة", "Language")).font(.cairo(16, .medium)).foregroundStyle(Color.textPrimary)
                    Spacer(minLength: 0)
                    LanguageSwitch().frame(width: 200)
                }
                .padding(.horizontal, 20).padding(.vertical, 8)
                .frame(minHeight: 56)
                Color.dividerLine.frame(height: 1)
                if app.session.isLoggedIn {
                    row(L("تسجيل الخروج", "Log out"), Image(systemName: "rectangle.portrait.and.arrow.forward")) {
                        app.signOut()
                    }
                }
                groupLabel(L("لماذا صفصافة", "Why Safsafah"))
                TrustStrip().padding(.horizontal, 16)
                Color.clear.frame(height: 24)
            }
        }
        .task(id: app.session.isLoggedIn) { await app.checkout.loadPoints() }
    }

    private var header: some View {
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
                Button { router.authReason = .general } label: {
                    Text(L("تسجيل الدخول", "Sign in")).font(.cairo(14, .bold)).foregroundStyle(.white)
                        .padding(.horizontal, 24).frame(height: 40)
                        .background(Color.brandPrimary, in: Capsule())
                }
                .padding(.top, 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(Color.primaryLight)
    }

    private func groupLabel(_ text: String) -> some View {
        Text(text).font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 8)
    }

    private func icon(_ image: Image) -> some View {
        image.renderingMode(.template).resizable().scaledToFit().frame(width: 22, height: 22)
            .foregroundStyle(Color.brandPrimary)
    }

    private func page(_ label: String, _ image: Image, _ page: String) -> some View {
        row(label, image) {
            if let url = URL(string: Site.url(page)) { openURL(url) }
        }
    }

    private func row(_ label: String, _ image: Image, action: @escaping () -> Void) -> some View {
        VStack(spacing: 0) {
            Button(action: action) {
                HStack(spacing: 16) {
                    icon(image)
                    Text(label).font(.cairo(16, .medium)).foregroundStyle(Color.textPrimary)
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 20)
                .frame(minHeight: 56)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            Color.dividerLine.frame(height: 1)
        }
    }
}
