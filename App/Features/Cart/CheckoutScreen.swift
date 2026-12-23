import SafsafahCore
import SwiftUI

struct CheckoutScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(CartModel.self) private var cart
    @State private var name = ""
    @State private var address = ""
    @State private var phone = ""
    @State private var notes = ""
    @State private var code = ""
    @State private var nameError = false
    @State private var addressError = false
    @State private var phoneError = false

    private var model: CheckoutStore { app.checkout }
    private var checkout: CheckoutState { app.checkout.state }
    private var isArabic: Bool { AppLanguage.current() == .ar }

    private var totals: CheckoutTotals {
        CheckoutTotals(cartSubtotal: cart.items.reduce(0) { $0 + $1.totalCost() }, promo: checkout.promo,
                       points: app.session.isLoggedIn ? checkout.points : nil, usePoints: checkout.usePoints)
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                Button {
                    model.reset()
                    router.navigate(.home)
                } label: {
                    Image(systemName: "arrow.backward").font(.system(size: 20)).foregroundStyle(Color.textPrimary)
                        .frame(width: 48, height: 48)
                }
                .accessibilityLabel(L("رجوع", "Back"))
                Text(L("تأكيد الطلب", "Place Order")).font(.cairo(20, .bold)).foregroundStyle(Color.textPrimary)
                    .padding(.horizontal, 8)
                Spacer()
            }
            .padding(.horizontal, 4)
            .frame(height: 64)

            if let order = checkout.placedOrder {
                success(order)
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        summary
                        promoCard
                        pointsCard
                        cashCard
                        delivery
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    .padding(.bottom, 24)
                }
                .scrollDismissesKeyboard(.interactively)
                submitBar
            }
        }
        .background(Color.screenBackground)
        .task {
            name = app.session.state.user?.name ?? ""
            phone = app.session.state.user?.mobile ?? ""
            code = model.savedCode
            await model.begin()
        }
    }

    private var summary: some View {
        let totals = self.totals
        return Card {
            title(L("ملخص الدفع", "Payment Summary"))
            line(L("المجموع الفرعي", "Subtotal"), formatPrice(totals.subtotal)).padding(.top, 12)
            line(L("رسوم التوصيل", "Delivery Fee"), totals.freeShipping ? L("مجاني", "Free") : formatPrice(totals.shipping),
                 totals.freeShipping ? .brandPrimary : .textPrimary).padding(.top, 8)
            if let promo = checkout.promo {
                line(L("خصم \(promo.code)", "Discount \(promo.code)"), "\u{200E}-" + formatPrice(promo.discount), .brandPrimary)
                    .padding(.top, 8)
            }
            if totals.pointsDiscount > 0 {
                line(L("خصم النقاط", "Points discount"), "\u{200E}-" + formatPrice(totals.pointsDiscount), .brandPrimary)
                    .padding(.top, 8)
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

    private var promoCard: some View {
        Card {
            title(L("كود الخصم", "Promo code"))
            HStack(spacing: 8) {
                TextField(L("أدخلي الكود", "Enter code"),
                          text: Binding(get: { code }, set: { code = $0.uppercased() }))
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .onSubmit { model.applyPromo(code) }
                    .disabled(checkout.isApplyingPromo)
                    .font(.cairo(16))
                    .padding(.horizontal, 16).frame(height: 56)
                    .overlay(RoundedRectangle(cornerRadius: 4)
                        .stroke(checkout.promoError != nil ? Color.errorRed : .gray, lineWidth: 1))
                Button { model.applyPromo(code) } label: {
                    Group {
                        if checkout.isApplyingPromo {
                            ProgressView().tint(.white)
                        } else {
                            Text(L("تطبيق", "Apply")).font(.cairo(14, .bold))
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24).frame(height: 56)
                    .background(Color.brandAccent, in: RoundedRectangle(cornerRadius: 8))
                }
                .disabled(code.trimmingCharacters(in: .whitespaces).isEmpty || checkout.isApplyingPromo)
                .opacity(code.trimmingCharacters(in: .whitespaces).isEmpty ? 0.4 : 1)
            }
            .padding(.top, 10)
            if let promo = checkout.promo {
                Button(L("إزالة الكود \(promo.code)", "Remove code \(promo.code)")) {
                    code = ""
                    model.removePromo()
                }
                .font(.cairo(14, .bold)).foregroundStyle(Color.errorRed)
                .disabled(checkout.isApplyingPromo || checkout.isPlacingOrder)
                .padding(.top, 10)
            }
            promoNote.padding(.top, 10)
        }
    }

    @ViewBuilder private var promoNote: some View {
        if let error = checkout.promoError {
            status(error, 0xB3261E, 0xFDECEA)
        } else if let promo = checkout.promo {
            status(L("تم تطبيق الكود \(promo.code) · وفّرتِ \(Int(promo.discount)) ج.م",
                     "Code \(promo.code) applied · You save EGP \(Int(promo.discount))"), 0x1B6B47, 0xE7F6EE)
        } else if !app.session.isLoggedIn {
            VStack(alignment: .leading, spacing: 4) {
                if checkout.promoNeedsLogin {
                    status(L("أكواد الخصم للحسابات المسجلة. سجّلي الدخول وهنطبّق الكود \(code) تلقائياً.",
                             "Promo codes need an account. Sign in and we'll apply \(code.isEmpty ? "your code" : code) automatically."),
                           0x7A5200, 0xFFF4DE)
                } else {
                    Text(L("سجّلي الدخول لاستخدام كود الخصم ونقاطك.", "Sign in to use a promo code or your points."))
                        .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                }
                Button(L("تسجيل الدخول", "Sign in")) { router.authReason = .promo }
                    .font(.cairo(14, .bold)).foregroundStyle(Color.brandPrimary)
            }
        }
    }

    private func status(_ text: String, _ color: UInt32, _ background: UInt32) -> some View {
        func rgb(_ v: UInt32) -> Color {
            Color(red: Double(v >> 16 & 0xFF) / 255, green: Double(v >> 8 & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
        }
        return Text(text).font(.cairo(12, .medium)).foregroundStyle(rgb(color))
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(rgb(background), in: RoundedRectangle(cornerRadius: 8))
    }

    @ViewBuilder private var pointsCard: some View {
        if app.session.isLoggedIn, let points = checkout.points, points.balance > 0, points.pointValue > 0 {
            let redeemable = totals.redeemablePoints
            Card {
                Text(L("نقاطك: \(points.balance)", "Your points: \(points.balance)"))
                    .font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary)
                    .padding(.bottom, 8)
                if redeemable > 0 {
                    Button { model.toggleUsePoints() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: checkout.usePoints ? "checkmark.square.fill" : "square")
                                .font(.system(size: 20)).foregroundStyle(Color.brandPrimary)
                            Text(L("استخدمي \(redeemable) نقطة واخصمي \(formatPrice(points.discountFor(redeemable)))",
                                   "Use \(redeemable) points for \(formatPrice(points.discountFor(redeemable))) off"))
                                .font(.cairo(14)).foregroundStyle(Color.textPrimary)
                        }
                    }
                    .buttonStyle(.plain)
                } else {
                    Text(L("تقدري تستخدمي النقاط من \(points.minPointsToRedeem) نقطة.",
                           "Points can be used from \(points.minPointsToRedeem) points."))
                        .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                }
            }
        }
    }

    private var cashCard: some View {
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

    private var delivery: some View {
        VStack(alignment: .leading, spacing: 12) {
            title(L("تفاصيل التوصيل", "Delivery Details"))
            field(L("الاسم بالكامل", "Full name"),
                  Binding(get: { name }, set: { name = $0; nameError = $0.trimmingCharacters(in: .whitespaces).isEmpty }),
                  error: nameError)
                .textContentType(.name)
            field(L("عنوان التوصيل", "Delivery Address"),
                  Binding(get: { address }, set: { address = $0; addressError = $0.isEmpty }),
                  error: addressError, axis: .vertical)
                .textContentType(.fullStreetAddress)
            field(L("رقم الهاتف", "Phone Number"),
                  Binding(get: { phone }, set: { phone = $0; phoneError = !isEgyptMobile($0) }),
                  error: phoneError)
                .keyboardType(.phonePad)
                .textContentType(.telephoneNumber)
            field(L("ملاحظات للتوصيل (اختياري)", "Delivery notes (optional)"), $notes, error: false, axis: .vertical)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func field(_ label: String, _ text: Binding<String>, error: Bool, axis: Axis = .horizontal) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.cairo(12)).foregroundStyle(error ? Color.errorRed : .textSecondary)
            TextField("", text: text, axis: axis).font(.cairo(16)).accessibilityLabel(label)
        }
        .padding(.horizontal, 16).padding(.vertical, 8)
        .overlay(RoundedRectangle(cornerRadius: 4).stroke(error ? Color.errorRed : .gray, lineWidth: 1))
    }

    private var submitBar: some View {
        VStack(spacing: 8) {
            if let error = checkout.error {
                Text(error).font(.cairo(12)).foregroundStyle(Color.errorRed).multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            }
            Button {
                nameError = name.trimmingCharacters(in: .whitespaces).isEmpty
                addressError = address.isEmpty
                phoneError = !isEgyptMobile(phone)
                guard !nameError, !addressError, !phoneError else { return }
                model.placeOrder(name: name, address: address, phone: phone, notes: notes)
            } label: {
                Group {
                    if checkout.isPlacingOrder {
                        ProgressView().tint(.white)
                    } else {
                        Text(L("تأكيد الطلب", "Place Order")).font(.cairo(16, .bold))
                    }
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 52)
                .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 8))
            }
            .disabled(checkout.isPlacingOrder || checkout.isApplyingPromo)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.screenBackground.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private func success(_ order: Order) -> some View {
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
            Button {
                model.reset()
                router.navigate(.home)
            } label: {
                Text(L("العودة للرئيسية", "Back to Home")).font(.cairo(14, .bold)).foregroundStyle(.white)
                    .frame(width: 200, height: 40)
                    .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 8))
            }
            .padding(.top, 32)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func title(_ text: String) -> some View {
        Text(text).font(.cairo(16, .bold)).foregroundStyle(Color.brandPrimary)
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

private struct Card<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .background(Color.surfaceFill, in: RoundedRectangle(cornerRadius: 12))
            .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
    }
}
