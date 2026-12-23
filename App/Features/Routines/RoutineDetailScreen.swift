import SafsafahCore
import SwiftUI

private let sage = Color(red: 0x8D / 255, green: 0xA7 / 255, blue: 0x8A / 255)
private let amber = Color(red: 0x7A / 255, green: 0x52 / 255, blue: 0)
private let amberBackground = Color(red: 1, green: 0xF4 / 255, blue: 0xDE / 255)
private let goodGreen = Color(red: 0x1B / 255, green: 0x6B / 255, blue: 0x47 / 255)
private let goodBackground = Color(red: 0xE7 / 255, green: 0xF6 / 255, blue: 0xEE / 255)
private let badRed = Color(red: 0xB3 / 255, green: 0x26 / 255, blue: 0x1E / 255)
private let badBackground = Color(red: 0xFD / 255, green: 0xEC / 255, blue: 0xEA / 255)

private enum StepGroup: CaseIterable {
    case morning, evening, extras

    var label: String {
        switch self {
        case .morning: return "☀️ " + L("الصباح", "Morning")
        case .evening: return "🌙 " + L("المساء", "Evening")
        case .extras: return "📅 " + L("إضافات", "Extras")
        }
    }

    func steps(_ schedule: RoutineSchedule) -> [RoutineStep] {
        switch self {
        case .morning: return schedule.morning
        case .evening: return schedule.evening
        case .extras: return schedule.extras
        }
    }
}

struct RoutineDetailScreen: View {
    let slug: String
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(CartModel.self) private var cart
    @State private var chosen: StepGroup?
    @State private var openFaqs: Set<Int> = []

    private var model: RoutineModel { app.routineModel }
    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        VStack(spacing: 0) {
            backRow
            switch model.detail {
            case .loading:
                ProgressView().tint(.brandPrimary).frame(maxWidth: .infinity, maxHeight: .infinity)
            case .failed:
                MessageWithAction(message: L("تعذر تحميل الروتين.", "We couldn't load this routine."),
                                  action: L("حاول مرة أخرى", "Try again")) { model.openDetail(slug) }
                    .frame(maxHeight: .infinity)
            case .notFound:
                MessageWithAction(message: L("هذا الروتين غير متاح حاليًا.", "This routine isn't available right now."),
                                  action: L("كل الروتينات", "All routines")) { router.routineSlug = nil }
                    .frame(maxHeight: .infinity)
            case .ready(let routine):
                content(routine)
            }
        }
        .background(Color.white)
        .task(id: slug) { model.openDetail(slug) }
    }

    private var backRow: some View {
        HStack(spacing: 0) {
            Button { router.routineSlug = nil } label: {
                Image(systemName: "arrow.backward").font(.system(size: 20)).frame(width: 48, height: 48)
            }
            .accessibilityLabel(L("رجوع", "Back"))
            Text(L("الروتينات", "Routines")).font(.cairo(14, .bold)).frame(maxWidth: .infinity, alignment: .leading)
            if case .ready(let routine) = model.detail {
                Button {
                    router.shareTarget = ShareTarget(title: routine.summary.name(isArabic), url: Site.routineURL(slug))
                } label: {
                    Image(systemName: "square.and.arrow.up").font(.system(size: 20)).frame(width: 48, height: 48)
                }
                .accessibilityLabel(L("مشاركة", "Share"))
            }
        }
        .foregroundStyle(Color.ink)
        .padding(.horizontal, 4).padding(.vertical, 2)
    }

    private func content(_ routine: RoutineDetail) -> some View {
        let summary = routine.summary
        let schedule = routine.schedule
        let groups = StepGroup.allCases.filter { !$0.steps(schedule).isEmpty }
        let current = chosen.flatMap { groups.contains($0) ? $0 : nil } ?? groups.first
        let steps = current?.steps(schedule) ?? []
        let dos = routine.dos(isArabic)
        let donts = routine.donts(isArabic)
        let faqs = routine.faqs(isArabic)
        return VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    hero(routine, summary)
                    if groups.isEmpty {
                        Text(L("لم تتم إضافة خطوات لهذا الروتين بعد.", "This routine has no steps yet."))
                            .font(.cairo(16)).foregroundStyle(Color.textSecondary).multilineTextAlignment(.center)
                            .frame(maxWidth: .infinity).padding(32)
                    } else {
                        heading(L("جدول الروتين", "Your schedule"), top: 24, bottom: 10)
                        if groups.count > 1 {
                            HStack(spacing: 8) {
                                ForEach(groups, id: \.self) { group in
                                    PillChip(label: group.label, selected: group == current) { chosen = group }
                                }
                            }
                            .padding(.horizontal, 16).padding(.bottom, 14)
                        }
                        ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                            stepCard(step, number: index + 1, isLast: index == steps.count - 1,
                                     showSchedule: current == .extras)
                        }
                    }
                    if !dos.isEmpty { doDont(L("افعلي", "Do"), dos, good: true) }
                    if !donts.isEmpty { doDont(L("تجنبي", "Don't"), donts, good: false) }
                    if !faqs.isEmpty {
                        heading(L("أسئلة شائعة", "Common questions"), top: 20, bottom: 6)
                        ForEach(Array(faqs.enumerated()), id: \.offset) { index, faq in faqRow(index, faq) }
                    }
                }
                .padding(.bottom, 16)
            }
            if !routine.steps.isEmpty { addBar(routine) }
        }
    }

    private func heading(_ text: String, top: CGFloat, bottom: CGFloat) -> some View {
        Text(text).font(.cairo(20, .extraBold)).foregroundStyle(Color.ink)
            .padding(.horizontal, 16).padding(.top, top).padding(.bottom, bottom)
    }

    private func hero(_ routine: RoutineDetail, _ summary: RoutineSummary) -> some View {
        let intro = summary.intro(isArabic)
        let results = summary.results(isArabic)
        return VStack(alignment: .leading, spacing: 0) {
            Pill(text: summary.isHair ? L("روتين للشعر", "Hair routine") : L("روتين للبشرة", "Skin routine"),
                 background: .white, color: .primaryDark)
            Text(summary.name(isArabic)).font(.cairo(24, .extraBold)).foregroundStyle(Color.ink).padding(.top, 10)
            if !intro.isEmpty {
                Text(intro).font(.cairo(16)).foregroundStyle(Color.textPrimary.opacity(0.8)).padding(.top, 6)
            }
            if !summary.skinTypes.isEmpty {
                attributes(L("مناسب لـ", "Made for"), summary.skinTypes).padding(.top, 12)
            }
            if !summary.skinConcerns.isEmpty {
                attributes(L("يعالج", "Targets"), summary.skinConcerns).padding(.top, 8)
            }
            HStack(spacing: 10) {
                stat(L("الخطوات", "Steps"), "\(routine.steps.count)")
                stat(L("الإجمالي", "Total"), formatPrice(routine.total))
            }
            .padding(.top, 14)
            if !results.isEmpty { stat(L("النتائج المتوقعة", "Expected results"), results).padding(.top, 10) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background(routineSand, in: RoundedRectangle(cornerRadius: 24))
        .padding(.horizontal, 16)
    }

    private func attributes(_ label: String, _ values: [RoutineAttribute]) -> some View {
        FlowLayout {
            Text(label).font(.cairo(14, .bold)).foregroundStyle(Color.textSecondary)
            ForEach(values) { Pill(text: $0.name(isArabic), background: .white, color: .primaryDark) }
        }
    }

    private func stat(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(label).font(.cairo(11)).foregroundStyle(Color.textSecondary)
            Text(value).font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14).padding(.vertical, 10)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
    }

    private func stepCard(_ step: RoutineStep, number: Int, isLast: Bool, showSchedule: Bool) -> some View {
        let product = step.product
        let label = step.label(isArabic)
        let amount = step.amount(isArabic)
        let instructions = step.instructions(isArabic)
        let warning = step.warning(isArabic)
        var chips: [String] = []
        if showSchedule { chips += [periodLabel(step.period), frequencyLabel(step)] }
        if !amount.isEmpty { chips.append(L("الكمية: \(amount)", "Amount: \(amount)")) }
        if let wait = step.waitMinutes { chips.append(L("انتظر \(wait) دقيقة", "Wait \(wait) min")) }

        return HStack(alignment: .top, spacing: 12) {
            VStack(spacing: 4) {
                Text(verbatim: "\(number)").font(.cairo(14, .extraBold)).foregroundStyle(.white)
                    .frame(width: 32, height: 32)
                    .background(Color.brandPrimary, in: Circle())
                if !isLast { sage.opacity(0.5).frame(width: 2).frame(maxHeight: .infinity) }
            }
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Text(label.isEmpty ? L("الخطوة \(number)", "Step \(number)") : label)
                        .font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
                    if step.isOptional {
                        Pill(text: L("اختياري", "Optional"), background: .white, color: sage, border: sage)
                    }
                }
                .frame(minHeight: 32)
                VStack(alignment: .leading, spacing: 10) {
                    productRow(product)
                    if !chips.isEmpty {
                        FlowLayout {
                            ForEach(chips, id: \.self) { Pill(text: $0, background: .primaryLight, color: .primaryDark) }
                        }
                    }
                    if !instructions.isEmpty {
                        VStack(alignment: .leading, spacing: 0) {
                            Text(L("طريقة الاستخدام", "How to use"))
                                .font(.cairo(11, .bold)).foregroundStyle(Color.textSecondary)
                            Text(instructions).font(.cairo(14)).foregroundStyle(Color.textPrimary.opacity(0.9))
                        }
                    }
                    if !warning.isEmpty {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 14))
                            Text(L("انتبهي: ", "Careful: ") + warning).font(.cairo(12))
                        }
                        .foregroundStyle(amber)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(amberBackground, in: RoundedRectangle(cornerRadius: 12))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color.dividerLine, lineWidth: 1))
            }
            .padding(.bottom, isLast ? 8 : 18)
        }
        .padding(.horizontal, 16)
        .fixedSize(horizontal: false, vertical: true)
    }

    private func productRow(_ product: Product) -> some View {
        HStack(spacing: 12) {
            AsyncImage(url: URL(string: product.imageUrl)) { $0.resizable().scaledToFit() } placeholder: { Color.clear }
                .padding(6)
                .frame(width: 84, height: 84)
                .background(Color.sectionBg, in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 0) {
                Text(product.brand(isArabic)).font(.cairo(12, .bold)).foregroundStyle(Color.brandPrimary).lineLimit(1)
                Text(product.name(isArabic)).font(.cairo(14, .bold)).foregroundStyle(Color.textPrimary).lineLimit(2)
                HStack {
                    Text(formatPrice(product.price)).font(.cairo(14, .extraBold)).foregroundStyle(Color.ink)
                    Spacer()
                    cartControl(product)
                }
                .padding(.top, 4)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture { router.productId = product.id }
    }

    @ViewBuilder private func cartControl(_ product: Product) -> some View {
        if !product.inStock {
            Text(L("غير متوفر", "Out of stock")).font(.cairo(12, .medium)).foregroundStyle(Color.textSecondary)
        } else {
            CartStepperControl(qty: cart.qty(product.id), onChangeQty: { cart.setQty(product.id, $0) },
                               color: .brandPrimary, height: 36) {
                Button { cart.add(product) } label: {
                    Image(systemName: "cart.badge.plus").font(.system(size: 16)).foregroundStyle(.white)
                        .frame(width: 36, height: 36)
                        .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 8))
                }
                .accessibilityLabel(L("أضف للسلة", "Add to cart"))
            }
        }
    }

    private func doDont(_ title: String, _ lines: [String], good: Bool) -> some View {
        let color = good ? goodGreen : badRed
        return VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.cairo(16, .extraBold)).foregroundStyle(color).padding(.bottom, 8)
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: good ? "checkmark" : "xmark").font(.system(size: 14, weight: .bold))
                        .foregroundStyle(color).padding(.top, 4)
                    Text(line).font(.cairo(14)).foregroundStyle(Color.textPrimary)
                }
                .padding(.vertical, 3)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(good ? goodBackground : badBackground, in: RoundedRectangle(cornerRadius: 18))
        .padding(.horizontal, 16).padding(.vertical, 6)
    }

    private func faqRow(_ index: Int, _ faq: RoutineFaq) -> some View {
        let open = openFaqs.contains(index)
        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation { openFaqs.formSymmetricDifference([index]) }
            } label: {
                HStack {
                    Text(faq.question).font(.cairo(16, .bold)).foregroundStyle(Color.ink)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: open ? "chevron.up" : "chevron.down").foregroundStyle(Color.brandPrimary)
                }
                .padding(.vertical, 8)
                .frame(minHeight: 52)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if open {
                Text(faq.answer).font(.cairo(16)).foregroundStyle(Color.textSecondary).padding(.bottom, 12)
            }
            Color.dividerLine.frame(height: 1)
        }
        .padding(.horizontal, 16)
    }

    private func addBar(_ routine: RoutineDetail) -> some View {
        let (buyable, soldOut) = purchasableProducts(routine.steps)
        let allInCart = !buyable.isEmpty && buyable.allSatisfy { cart.qty($0.id) > 0 }
        return VStack(alignment: .leading, spacing: 6) {
            if !soldOut.isEmpty {
                Text(L("\(soldOut.count) منتج غير متوفر وسيُترك خارج السلة.",
                       "\(soldOut.count) out-of-stock \(soldOut.count == 1 ? "product" : "products") will be left out."))
                    .font(.cairo(12, .medium)).foregroundStyle(Color.textSecondary)
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(L("الروتين كله", "Whole routine")).font(.cairo(11)).foregroundStyle(Color.textSecondary)
                    Text(formatPrice(routine.total)).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
                }
                Button {
                    if allInCart { router.cartOpen = true } else { cart.addRoutine(buyable, soldOut: soldOut.count) }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: allInCart ? "checkmark" : "cart.fill")
                        Text(buyable.isEmpty ? L("غير متوفر حاليًا", "Out of stock")
                             : allInCart ? L("الروتين في السلة، عرض السلة", "In your cart, view cart")
                             : L("أضف الروتين كله للسلة", "Add the whole routine"))
                            .font(.cairo(14, .bold)).lineLimit(1)
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity).frame(height: 52)
                    .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: 14))
                }
                .disabled(buyable.isEmpty)
                .opacity(buyable.isEmpty ? 0.4 : 1)
            }
        }
        .padding(.horizontal, 16).padding(.vertical, 10)
        .background(Color.white.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private func periodLabel(_ period: RoutinePeriod) -> String {
        switch period {
        case .am: return L("صباحًا", "Morning")
        case .pm: return L("مساءً", "Evening")
        case .both: return L("صباحًا ومساءً", "Morning & evening")
        }
    }

    private func frequencyLabel(_ step: RoutineStep) -> String {
        let weekly = L("مرة في الأسبوع", "Once a week")
        switch step.frequency {
        case .daily: return L("يوميًا", "Every day")
        case .everyOtherDay: return L("يوم بعد يوم", "Every other day")
        case .timesPerWeek:
            return step.timesPerWeek.map { L("\($0) مرات في الأسبوع", "\($0) times a week") } ?? weekly
        case .weekly: return weekly
        case .asNeeded: return L("عند الحاجة", "When needed")
        }
    }
}
