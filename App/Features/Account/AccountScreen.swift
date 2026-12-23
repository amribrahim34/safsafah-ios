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
                AccountHeader()
                MenuRow(label: L("المفضلة", "Favorites"), image: Image(systemName: "heart")) { router.navigate(.favorites) }
                MenuRow(label: L("اختبار البشرة", "Skin quiz"), image: Image(systemName: "face.smiling")) { router.navigate(.quiz) }
                MenuRow(label: L("روتينات العناية", "Care routines"), image: Image(systemName: "calendar")) { router.navigate(.routines) }
                MenuRow(label: L("انضم لبرنامج التعاون", "Join as a collaborator"), image: Image(systemName: "star.fill")) {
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
                    MenuIcon(image: Image("ic_globe"))
                    Text(L("اللغة", "Language")).font(.cairo(16, .medium)).foregroundStyle(Color.textPrimary)
                    Spacer(minLength: 0)
                    LanguageSwitch().frame(width: 200)
                }
                .padding(.horizontal, 20).padding(.vertical, 8)
                .frame(minHeight: 56)
                Color.dividerLine.frame(height: 1)
                if app.user != nil {
                    MenuRow(label: L("تسجيل الخروج", "Log out"), image: Image(systemName: "rectangle.portrait.and.arrow.forward")) {
                        app.signOut()
                    }
                }
                groupLabel(L("لماذا صفصافة", "Why Safsafah"))
                TrustStrip().padding(.horizontal, 16)
                Color.clear.frame(height: 24)
            }
        }
        .task(id: app.user != nil) { await app.checkout.loadPoints() }
    }

    private func groupLabel(_ text: String) -> some View {
        Text(text).font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
            .padding(.horizontal, 20).padding(.top, 20).padding(.bottom, 8)
    }

    private func page(_ label: String, _ image: Image, _ page: String) -> some View {
        MenuRow(label: label, image: image) {
            if let url = URL(string: Site.url(page)) { openURL(url) }
        }
    }
}
