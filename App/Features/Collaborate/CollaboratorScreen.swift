import SafsafahCore
import SwiftUI
import UIKit

struct CollaboratorScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(\.openURL) private var openURL
    @State private var openQuestions: Set<Int> = []

    private var model: CollaboratorStore { app.collaborator }
    private var draft: CollaboratorState { app.collaborator.state }

    var body: some View {
        // Read so the page redraws after signing in or out.
        let isLoggedIn = app.user != nil
        let collaboration = isLoggedIn ? draft.collaboration : nil
        let canApply = collaboration?.canApply == true
        let member = collaboration != nil && !canApply

        return ScrollViewReader { scroll in
            ChromeScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    hero(onApply: !isLoggedIn ? { router.authReason = .collaborate }
                         : canApply ? { withAnimation { scroll.scrollTo("form", anchor: .top) } } : nil)
                    if member, let collaboration { membership(collaboration) }
                    if !member {
                        steps
                        benefits
                    }
                    VStack(alignment: .leading, spacing: 12) {
                        if !isLoggedIn {
                            Text(L("ملفك كمتعاون مرتبط بحسابك على صفصافة. سجّل الدخول للتقديم.",
                                   "Your collaborator profile is attached to your Safsafah account. Sign in to apply."))
                                .font(.cairo(16)).foregroundStyle(Color.textSecondary)
                            primary(L("سجّل الدخول وقدّم طلبك", "Sign in to apply")) { router.authReason = .collaborate }
                        } else if draft.isLoading && draft.collaboration == nil {
                            ProgressView().frame(maxWidth: .infinity)
                        } else if let error = draft.loadError {
                            Text(error).font(.cairo(14)).foregroundStyle(Color.errorRed)
                            primary(L("إعادة المحاولة", "Try again")) { Task { await model.load() } }
                        } else if canApply {
                            form
                        }
                    }
                    .padding(16)
                    .id("form")
                    promise
                    questions
                }
            }
        }
        .background(Color.white)
        .task(id: isLoggedIn) {
            if isLoggedIn { await model.load() } else { model.reset() }
        }
    }

    private func hero(onApply: (() -> Void)?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(L("شارك ما تحبه، واربح من كل طلب.", "Share what you love. Earn on every order."))
                .font(.cairo(24, .extraBold)).foregroundStyle(.white)
            Text(L("انضم إلى برنامج التعاون مع صفصافة. تحصل على كود خصم باسمك تشاركه مع متابعيك. يوفّرون في طلباتهم، وأنت تربح عمولة على كل طلب يتم بكودك.",
                   "Join the Safsafah collaboration program. You get a personal promo code to share with your followers. They save on their order, and you earn a commission on every order placed with your code."))
                .font(.cairo(16)).foregroundStyle(.white.opacity(0.85)).padding(.top, 8)
            if let onApply {
                Button(action: onApply) {
                    Text(L("قدّم طلب الانضمام", "Apply to join")).font(.cairo(14, .bold)).foregroundStyle(Color.ink)
                        .padding(.horizontal, 24).frame(height: 48)
                        .background(Color.white, in: Capsule())
                }
                .padding(.top, 16)
            }
            Color.clear
                .aspectRatio(16 / 10, contentMode: .fit)
                .overlay { Image("banner_collaborate").resizable().scaledToFill() }
                .clipShape(RoundedRectangle(cornerRadius: 20))
                .padding(.top, 16)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.ink)
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text).font(.cairo(20, .extraBold)).foregroundStyle(Color.ink)
    }

    private func titled(_ title: String, _ body: String, _ marker: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text(marker).font(.cairo(24, .extraBold)).foregroundStyle(Color.brandPrimary)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.cairo(16, .bold)).foregroundStyle(Color.textPrimary)
                Text(body).font(.cairo(14)).foregroundStyle(Color.textSecondary)
            }
        }
    }

    private var steps: some View {
        let items = [
            (L("قدّم طلبك", "Apply"),
             L("سجّل الدخول واملأ طلباً قصيراً: أين يتابعك جمهورك وما الكود الذي تفضّله.",
               "Log in and fill in a short application: where your audience follows you and the code you would like.")),
            (L("احصل على كودك", "Get your code"),
             L("بعد الموافقة ننشئ لك كود الخصم الخاص بك ونتفق معك على نسبة العمولة.",
               "Once we approve you, we create your personal promo code and agree your commission rate with you.")),
            (L("شاركه", "Share it"),
             L("كل من يكتبه عند إتمام الطلب يحصل على الخصم، ويُسجَّل الطلب باسمك.",
               "Anyone who enters it at checkout gets the discount, and the order is linked to you.")),
            (L("اربح واستلم أرباحك", "Earn and get paid"),
             L("عند تسليم الطلب تُضاف عمولتك إلى رصيدك. الطلبات الملغاة والمستردة لا تحقق شيئاً.",
               "When an order is delivered, your commission is added to your balance. Canceled and refunded orders earn nothing.")),
        ]
        return VStack(alignment: .leading, spacing: 14) {
            sectionTitle(L("طريقة العمل", "How it works"))
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in titled(item.0, item.1, "\(index + 1)") }
        }
        .padding(16)
    }

    private var benefits: some View {
        let items = [
            (L("كود يحمل اسمك", "A code with your name on it"),
             L("يحصل متابعوك على خصم حقيقي، فيسهل عليهم أن يستجيبوا لترشيحك.",
               "Your followers get a real discount, so recommending Safsafah is easy to say yes to.")),
            (L("عمولة على كل طلب مكتمل", "Commission on every completed order"),
             L("تربح نسبة من قيمة الطلب بعد الخصم، دون احتساب الشحن.",
               "You earn a percentage of the order value after the discount, with shipping excluded.")),
            (L("متابعة كل شيء", "See everything"),
             L("ترى كودك وأرباحك والطلبات التي تمت به.", "Your code, your earnings and the orders made with it.")),
        ]
        return VStack(alignment: .leading, spacing: 14) {
            sectionTitle(L("ماذا تحصل عليه", "What you get"))
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in titled(item.0, item.1, "•") }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.primaryLight)
    }

    private var promise: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L("ما نطلبه منك", "What we ask in return")).font(.cairo(16, .bold)).foregroundStyle(Color.ink)
            Text(L("رشّح المنتجات بصدق وقل لجمهورك ما تراه حقاً. نرجو ألا تَعِد بنتائج طبية، وألا تقدّم منتجاً تجميلياً على أنه علاج.",
                   "Recommend products honestly and tell your audience what you really think. Please do not promise medical results or present a cosmetic product as a treatment."))
                .font(.cairo(14)).foregroundStyle(Color.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.brandPrimary.opacity(0.25), lineWidth: 1))
        .padding(16)
    }

    private var questions: some View {
        let items = [
            (L("هل الانضمام مجاني؟", "Does it cost anything to join?"),
             L("نعم. الانضمام مجاني، ولا يوجد حد أدنى من الطلبات.",
               "No. Joining is free, and there is no minimum number of orders.")),
            (L("متى يُحتسب الطلب؟", "When does an order count?"),
             L("بعد تسليمه. الطلبات الملغاة أو المستردة أو الفاشلة لا تحقق عمولة.",
               "Once it has been delivered. Canceled, refunded or failed orders earn no commission.")),
            (L("كيف أستلم أرباحي؟", "How do I get paid?"),
             L("نحوّل أرباحك إلى الحساب الذي زوّدتنا به، مثل محفظة إلكترونية أو حساب بنكي.",
               "We transfer your earnings to the account you gave us, such as a mobile wallet or a bank account.")),
        ]
        return VStack(alignment: .leading, spacing: 0) {
            sectionTitle(L("أسئلة قد تخطر لك", "Questions you may have")).padding(.bottom, 12)
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                let open = openQuestions.contains(index)
                Button {
                    openQuestions.formSymmetricDifference([index])
                } label: {
                    HStack {
                        Text(item.0).font(.cairo(16, .bold)).foregroundStyle(Color.textPrimary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Image(systemName: open ? "chevron.up" : "chevron.down").foregroundStyle(Color.brandPrimary)
                    }
                    .frame(minHeight: 52)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                if open {
                    Text(item.1).font(.cairo(16)).foregroundStyle(Color.textSecondary).padding(.bottom, 12)
                }
                Color.dividerLine.frame(height: 1)
            }
        }
        .padding(16)
    }

    private func primary(_ text: String, enabled: Bool = true, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text).font(.cairo(14, .bold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(Color.ink, in: Capsule())
        }
        .disabled(!enabled)
        .opacity(enabled ? 1 : 0.4)
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 8) {
            sectionTitle(L("قدّم طلب الانضمام", "Apply to join"))
            if draft.collaboration?.profile?.status == "REJECTED" {
                Text(L("لم نتمكن من قبول طلبك السابق. يمكنك التقديم مرة أخرى بروابط محدّثة.",
                       "We could not approve your last application. You are welcome to apply again with updated links."))
                    .font(.cairo(14)).foregroundStyle(Color.discountRed)
            }
            Text(L("أضف رابطاً واحداً على الأقل لحسابك أو صفحتك.", "Add at least one link to your profile or page."))
                .font(.cairo(14)).foregroundStyle(Color.textSecondary)
            field(.instagram, L("رابط إنستجرام", "Instagram link"), .URL)
            field(.tiktok, L("رابط تيك توك", "TikTok link"), .URL)
            field(.facebook, L("رابط فيسبوك", "Facebook link"), .URL)
            field(.youtube, L("رابط يوتيوب", "YouTube link"), .URL)
            field(.code, L("الكود الذي تفضّله (اختياري)", "Code you would like (optional)"))
            field(.method, L("طريقة استلام الأرباح (اختياري)", "Payout method (optional)"))
            field(.details, L("الرقم أو الحساب (اختياري)", "Number or account (optional)"))
            if let error = draft.formError {
                Text(error).font(.cairo(14)).foregroundStyle(Color.errorRed)
            }
            primary(draft.isSubmitting ? L("جارٍ الإرسال…", "Sending…") : L("أرسل الطلب", "Send application"),
                    enabled: !draft.isSubmitting) { model.submit() }
        }
    }

    private func field(_ field: ApplicationField, _ label: String, _ keyboard: UIKeyboardType = .default) -> some View {
        let error = draft.errors[field]
        return VStack(alignment: .leading, spacing: 4) {
            TextField(label, text: Binding(get: { draft.values[field] ?? "" }, set: { model.set(field, $0) }))
                .font(.cairo(16))
                .keyboardType(keyboard)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 16).frame(height: 56)
                .overlay(RoundedRectangle(cornerRadius: 4).stroke(error == nil ? Color.gray : .errorRed, lineWidth: 1))
            if let error {
                Text(error).font(.cairo(12)).foregroundStyle(Color.errorRed).padding(.horizontal, 16)
            }
        }
    }

    private func membership(_ collaboration: Collaboration) -> some View {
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
            title = draft.justApplied ? L("استلمنا طلبك", "We received your application")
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

            ForEach(profile?.promoCodes ?? [], id: \.code) { codeCard($0) }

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

    private func codeCard(_ code: CollaboratorCode) -> some View {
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

    private func figure(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.cairo(16)).foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value).font(.cairo(16, .bold)).foregroundStyle(Color.textPrimary)
        }
    }
}
