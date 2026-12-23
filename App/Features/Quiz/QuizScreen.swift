import SafsafahCore
import SwiftUI

private let ingredientsShown = 16

struct QuizScreen: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router
    @Environment(FavoritesModel.self) private var favorites
    @State private var avoiding = false
    @State private var query = ""

    private var state: QuizState { app.quiz.state }
    private var model: QuizModel { app.quiz.model }
    private var isArabic: Bool { AppLanguage.current() == .ar }

    var body: some View {
        VStack(spacing: 0) {
            ChromeScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let options = state.options {
                        if state.showResults {
                            results(options)
                        } else {
                            if state.step == 0 { intro }
                            progress
                            switch state.step {
                            case 0: skinTypeStep(options.skinTypes)
                            case 1: concernStep(options.concerns)
                            default: ingredientStep(options.ingredients)
                            }
                        }
                    } else if state.loadFailed {
                        centered {
                            Text(L("تعذر تحميل الأسئلة", "We couldn't load the questions")).font(.cairo(16, .bold))
                            Button(L("حاول مرة أخرى", "Try again")) { Task { await model.loadOptions() } }
                                .font(.cairo(14, .medium)).buttonStyle(.borderedProminent)
                        }
                    } else {
                        centered {
                            ProgressView()
                            Text(L("جاري تحميل الأسئلة...", "Loading the questions..."))
                                .font(.cairo(14)).foregroundStyle(Color.textSecondary)
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            // Each step and the results start from the top.
            .id("\(state.step)-\(state.showResults)")
            if state.options != nil && !state.showResults { navigation }
        }
        .background(Color.white)
        .task { await model.loadOptions() }
    }

    private func centered(@ViewBuilder _ content: () -> some View) -> some View {
        VStack(spacing: 12) { content() }.frame(maxWidth: .infinity).padding(48)
    }

    private var intro: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(L("اعرف المنتجات المناسبة لبشرتك", "Find the right skincare for your skin"))
                .font(.cairo(24, .extraBold)).foregroundStyle(Color.ink)
            Text(L("3 أسئلة سريعة في حوالي 30 ثانية، وبعدها نرشح لك منتجات تناسب بشرتك.",
                   "Three quick questions, about 30 seconds. We'll match you with products that suit your skin."))
                .font(.cairo(16)).foregroundStyle(Color.textSecondary)
        }
        .padding(.bottom, 16)
    }

    private var progress: some View {
        let names = [L("نوع البشرة", "Skin type"), L("المشاكل", "Concerns"), L("التفضيلات", "Preferences")]
        return HStack(alignment: .top, spacing: 8) {
            ForEach(names.indices, id: \.self) { index in
                let reached = index <= state.step
                Button { if index < state.step { model.goToStep(index) } } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        RoundedRectangle(cornerRadius: 3).fill(reached ? Color.brandPrimary : .dividerLine)
                            .frame(height: 6)
                        Text(names[index])
                            .font(.cairo(11, index == state.step ? .bold : .regular))
                            .foregroundStyle(reached ? Color.ink : .textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.bottom, 16)
    }

    private func stepTitle(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.cairo(20, .bold)).foregroundStyle(Color.ink)
            Text(description).font(.cairo(14)).foregroundStyle(Color.textSecondary)
        }
        .padding(.bottom, 14)
    }

    private func choice(_ label: String, _ selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                Text(label)
                    .font(.cairo(16, selected ? .bold : .medium))
                    .foregroundStyle(selected ? Color.ink : .textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if selected { Image(systemName: "checkmark").foregroundStyle(Color.brandPrimary) }
            }
            .padding(.horizontal, 14).padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56, maxHeight: .infinity)
            .background(selected ? Color.primaryLight : .white, in: RoundedRectangle(cornerRadius: 14))
            .overlay(RoundedRectangle(cornerRadius: 14)
                .strokeBorder(selected ? Color.brandPrimary : .dividerLine, lineWidth: selected ? 2 : 1))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private func skinTypeStep(_ types: [FilterOption]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            stepTitle(L("ما نوع بشرتك؟", "What's your skin type?"), L("اختر الأقرب لبشرتك", "Pick the one that fits best"))
            VStack(spacing: 10) {
                ForEach(types) { type in
                    choice(type.name(isArabic), state.answers.skinTypeId == type.id) { model.selectSkinType(type.id) }
                }
            }
        }
    }

    private func concernStep(_ concerns: [FilterOption]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            stepTitle(L("ما هي مشاكل بشرتك الأساسية؟", "What are your main skin concerns?"),
                      L("اختر كل ما ينطبق عليك", "Choose everything that applies"))
            Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                ForEach(Array(stride(from: 0, to: concerns.count, by: 2)), id: \.self) { start in
                    GridRow {
                        ForEach(concerns[start..<min(start + 2, concerns.count)]) { concern in
                            choice(concern.name(isArabic), state.answers.concernIds.contains(concern.id)) {
                                model.toggleConcern(concern.id)
                            }
                        }
                        if start + 1 == concerns.count { Color.clear.gridCellUnsizedAxes(.vertical) }
                    }
                }
            }
        }
    }

    private func chip(_ label: String, _ selected: Bool, fill: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if selected { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
                Text(label).font(.cairo(14, fill ? .bold : .medium))
            }
            .foregroundStyle(selected ? Color.ink : .textPrimary)
            .padding(.horizontal, 12)
            .frame(maxWidth: fill ? .infinity : nil, minHeight: fill ? 44 : 32)
            .background(selected ? Color.primaryLight : .clear, in: RoundedRectangle(cornerRadius: 8))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(selected ? Color.clear : .dividerLine, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func ingredientStep(_ ingredients: [FilterOption]) -> some View {
        let answers = state.answers
        let selected = avoiding ? answers.avoidedIds : answers.preferredIds
        let text = query.trimmingCharacters(in: .whitespaces)
        var seen = Set<Int>()
        let visible = text.isEmpty
            ? (ingredients.filter { selected.contains($0.id) } + ingredients.prefix(ingredientsShown))
                .filter { seen.insert($0.id).inserted }
            : Array(ingredients.filter {
                $0.nameEn.localizedCaseInsensitiveContains(text) || $0.nameAr.contains(text)
            }.prefix(40))
        return VStack(alignment: .leading, spacing: 0) {
            stepTitle(L("هل هناك شيء نعرفه عن بشرتك؟", "Anything we should know?"),
                      L("اختياري. إذا لم تكن متأكدًا، انتقل مباشرة إلى نتيجتك.",
                        "Optional. If you're not sure, go straight to your results."))
            HStack(spacing: 8) {
                let look = L("أبحث عن", "Look for")
                let avoid = L("أتجنب", "Avoid")
                chip(answers.preferredIds.isEmpty ? look : "\(look) (\(answers.preferredIds.count))", !avoiding,
                     fill: true) { avoiding = false }
                chip(answers.avoidedIds.isEmpty ? avoid : "\(avoid) (\(answers.avoidedIds.count))", avoiding,
                     fill: true) { avoiding = true }
            }
            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass").foregroundStyle(Color.textSecondary)
                TextField(L("ابحث في المكونات", "Search ingredients"), text: $query).font(.cairo(16))
            }
            .padding(.horizontal, 12).frame(height: 56)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gray, lineWidth: 1))
            .padding(.vertical, 8)
            if visible.isEmpty {
                Text(L("لا يوجد مكون مطابق", "No ingredient matches"))
                    .font(.cairo(14)).foregroundStyle(Color.textSecondary)
            }
            FlowLayout {
                ForEach(visible) { ingredient in
                    chip(ingredient.name(isArabic), selected.contains(ingredient.id)) {
                        if avoiding { model.toggleAvoided(ingredient.id) } else { model.togglePreferred(ingredient.id) }
                    }
                }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(L("الحساسية (اختياري)", "Allergies (optional)"))
                    .font(.cairo(12)).foregroundStyle(Color.textSecondary)
                TextField(L("مثال: حساسية من العطور", "Example: fragrance sensitivity"),
                          text: Binding(get: { state.answers.allergies }, set: { model.setAllergies($0) }),
                          axis: .vertical)
                    .font(.cairo(16))
                    .padding(.horizontal, 16).padding(.vertical, 12)
                    .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.gray, lineWidth: 1))
                Text(verbatim: "\(answers.allergies.count)/\(allergiesMax)")
                    .font(.cairo(12)).foregroundStyle(Color.textSecondary)
            }
            .padding(.top, 12)
        }
    }

    private var navigation: some View {
        let ready = state.answers.canLeave(state.step)
        let hint: String? = state.saveFailed
            ? L("تعذر حفظ ملفك. تحقق من الاتصال بالإنترنت وحاول مرة أخرى.",
                "We couldn't save your profile. Check your connection and try again.")
            : ready ? nil
            : state.step == 0 ? L("اختر نوع بشرتك للمتابعة", "Choose your skin type to continue")
            : L("اختر مشكلة واحدة على الأقل للمتابعة", "Choose at least one concern to continue")
        let next = state.saving ? L("جاري الحفظ...", "Saving...")
            : state.step < quizSteps - 1 ? L("التالي", "Next")
            : app.session.isLoggedIn ? L("احفظ واعرض نتيجتي", "Save and see my results")
            : L("اعرض نتيجتي", "See my results")
        return VStack(spacing: 6) {
            if let hint {
                Text(hint).font(.cairo(12, .medium))
                    .foregroundStyle(state.saveFailed ? Color.errorRed : .textSecondary)
                    .multilineTextAlignment(.center).frame(maxWidth: .infinity)
            }
            HStack(spacing: 10) {
                if state.step > 0 {
                    Button { model.goToStep(state.step - 1) } label: {
                        Text(L("رجوع", "Back")).font(.cairo(14, .medium)).foregroundStyle(Color.brandPrimary)
                            .padding(.horizontal, 24).frame(height: 48)
                            .overlay(Capsule().stroke(Color.dividerLine, lineWidth: 1))
                    }
                }
                primaryButton(next, shape: 24) {
                    if state.step < quizSteps - 1 { model.goToStep(state.step + 1) } else { model.finish() }
                }
                .disabled(!ready || state.saving)
                .opacity(!ready || state.saving ? 0.4 : 1)
            }
        }
        .padding(12)
        .background(Color.white.shadow(.drop(color: .black.opacity(0.12), radius: 8, y: -2)))
    }

    private func primaryButton(_ text: String, shape: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(text).font(.cairo(14, .bold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).frame(height: 48)
                .background(Color.brandPrimary, in: RoundedRectangle(cornerRadius: shape))
        }
    }

    private func results(_ options: QuizOptions) -> some View {
        let answers = state.answers
        let muted = Color.white.opacity(0.75)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(L("نوع البشرة", "Skin type")).font(.cairo(12, .medium)).foregroundStyle(muted)
                Text(options.skinTypes.first { $0.id == answers.skinTypeId }?.name(isArabic) ?? "")
                    .font(.cairo(28, .extraBold)).foregroundStyle(.white)
                Text(L("المشاكل", "Concerns")).font(.cairo(12, .medium)).foregroundStyle(muted).padding(.top, 12)
                FlowLayout {
                    ForEach(options.concerns.filter { answers.concernIds.contains($0.id) }) { concern in
                        Text(concern.name(isArabic)).font(.cairo(14, .medium)).foregroundStyle(.white)
                            .padding(.horizontal, 12).padding(.vertical, 4)
                            .background(Color.white.opacity(0.15), in: Capsule())
                    }
                }
                picked(L("أبحث عن", "Looking for"), answers.preferredIds, options)
                picked(L("أتجنب", "Avoiding"), answers.avoidedIds, options)
                if state.saved {
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark.circle.fill")
                        Text(L("تم الحفظ في ملفك", "Saved to your profile")).font(.cairo(14, .semiBold))
                    }
                    .foregroundStyle(Color.primaryLight)
                    .padding(.top, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(20)
            .background(Color.ink, in: RoundedRectangle(cornerRadius: 24))

            Text(L("مختارة لبشرتك", "Picked for your skin"))
                .font(.cairo(20, .bold)).foregroundStyle(Color.ink)
                .padding(.top, 20).padding(.bottom, 10)
            matches
            routineMatches

            Button(L("أعد الاختبار", "Retake the quiz")) { model.retake() }
                .font(.cairo(14, .bold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            savePrompt
        }
    }

    @ViewBuilder private func picked(_ label: String, _ ids: Set<Int>, _ options: QuizOptions) -> some View {
        if !ids.isEmpty {
            let names = options.ingredients.filter { ids.contains($0.id) }.map { $0.name(isArabic) }
            Text(verbatim: "\(label): \(names.joined(separator: "، "))")
                .font(.cairo(12)).foregroundStyle(.white).padding(.top, 10)
        }
    }

    @ViewBuilder private var matches: some View {
        switch state.matches {
        case .loading:
            centered { ProgressView() }
        case .failed:
            centered {
                Text(L("تعذر تحميل النتائج.", "We couldn't load your matches."))
                    .font(.cairo(14)).foregroundStyle(Color.textSecondary)
                Button(L("حاول مرة أخرى", "Try again")) { model.loadMatches() }
                    .font(.cairo(14, .medium)).buttonStyle(.borderedProminent)
            }
        case .ready(let products, let total, let filters, let relaxed):
            if products.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text(L("لا توجد منتجات تطابق إجاباتك حاليًا. تصفح المتجر أو أعد الاختبار.",
                           "No products match your answers yet. Browse the shop or retake the quiz."))
                        .font(.cairo(14)).foregroundStyle(Color.textSecondary)
                    primaryButton(L("تصفح المتجر", "Browse the shop"), shape: 24) { app.openCatalog() }
                }
            } else {
                VStack(alignment: .leading, spacing: 0) {
                    if relaxed {
                        Text(L("لا يوجد منتج يجمع نوع بشرتك مع هذه المشاكل، فهذه منتجات للمشاكل التي اخترتها.",
                               "Nothing matches both your skin type and concerns, so these target your concerns."))
                            .font(.cairo(12)).foregroundStyle(Color.textSecondary).padding(.bottom, 10)
                    }
                    // Full width: cancel the page's side padding.
                    ProductPairs(products: products, favoriteIds: favorites.ids, actions: app.cardActions)
                        .padding(.horizontal, -16)
                    primaryButton(L("اعرض كل النتائج (\(total))", "See all matches (\(total))"), shape: 24) {
                        app.openCatalog(filters)
                    }
                    .padding(.top, 14)
                }
            }
        }
    }

    @ViewBuilder private var routineMatches: some View {
        if !state.routines.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(L("روتينات تناسبك", "Routines for you")).font(.cairo(20, .bold)).foregroundStyle(Color.ink)
                Text(L("خطوات كاملة صباحًا ومساءً لنفس مشاكل بشرتك.", "Full morning and evening steps for your skin concerns."))
                    .font(.cairo(14)).foregroundStyle(Color.textSecondary)
                VStack(spacing: 12) {
                    ForEach(state.routines) { routine in
                        RoutineCard(routine: routine) { router.openRoutine(routine) }
                    }
                }
                .padding(.top, 10)
                Button(L("كل الروتينات", "All routines")) { router.navigate(.routines) }
                    .font(.cairo(14, .bold)).padding(.vertical, 8)
            }
            .padding(.top, 24)
        }
    }

    @ViewBuilder private var savePrompt: some View {
        if !app.session.isLoggedIn {
            VStack(alignment: .leading, spacing: 4) {
                Text(L("احفظ ملف بشرتك", "Keep your skin profile")).font(.cairo(16, .extraBold)).foregroundStyle(Color.ink)
                Text(L("إجاباتك محفوظة على هذا الهاتف. سجّل الدخول أو أنشئ حسابًا لتُحفظ في ملفك وتحصل على ترشيحات أدق.",
                       "Your answers are saved on this phone. Sign in or create an account to keep them in your profile and get better matches."))
                    .font(.cairo(14)).foregroundStyle(Color.textSecondary)
                primaryButton(L("سجّل الدخول أو أنشئ حسابًا", "Sign in or create an account"), shape: 12) {
                    router.authReason = .saveQuiz
                }
                .padding(.top, 6)
            }
            .padding(16)
            .background(Color.primaryLight, in: RoundedRectangle(cornerRadius: 20))
        } else if state.saving {
            Text(L("جاري حفظ ملفك...", "Saving your profile..."))
                .font(.cairo(14)).foregroundStyle(Color.textSecondary).frame(maxWidth: .infinity)
        } else if state.saveFailed {
            Text(L("تعذر حفظ ملفك. تحقق من الاتصال وحاول مرة أخرى.",
                   "We couldn't save your profile. Check your connection and try again."))
                .font(.cairo(12)).foregroundStyle(Color.errorRed)
            Button(L("إعادة حفظ الملف", "Save again")) { model.finish() }
                .font(.cairo(14, .medium)).buttonStyle(.borderedProminent)
        }
    }
}
