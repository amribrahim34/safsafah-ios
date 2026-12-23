import SafsafahCore
import SwiftUI

struct QuizProductMatches: View {
    @Environment(AppModel.self) private var app
    @Environment(FavoritesModel.self) private var favorites

    var body: some View {
        switch app.quiz.state.matches {
        case .loading:
            ProgressView().frame(maxWidth: .infinity).padding(48)
        case .failed:
            MessageWithAction(message: L("تعذر تحميل النتائج.", "We couldn't load your matches."),
                              action: L("حاول مرة أخرى", "Try again")) { app.quiz.model.loadMatches() }
        case .ready(let products, let total, let filters, let relaxed):
            if products.isEmpty { empty } else { list(products, total, filters, relaxed) }
        }
    }

    private var empty: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("لا توجد منتجات تطابق إجاباتك حاليًا. تصفح المتجر أو أعد الاختبار.",
                   "No products match your answers yet. Browse the shop or retake the quiz."))
                .font(.cairo(14)).foregroundStyle(Color.textSecondary)
            PrimaryButton(title: L("تصفح المتجر", "Browse the shop"), height: 48, cornerRadius: 24) { app.openCatalog() }
        }
    }

    private func list(_ products: [Product], _ total: Int, _ filters: CatalogFilters, _ relaxed: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if relaxed {
                Text(L("لا يوجد منتج يجمع نوع بشرتك مع هذه المشاكل، فهذه منتجات للمشاكل التي اخترتها.",
                       "Nothing matches both your skin type and concerns, so these target your concerns."))
                    .font(.cairo(12)).foregroundStyle(Color.textSecondary).padding(.bottom, 10)
            }
            // Full width: cancel the page's side padding.
            ProductPairs(products: products, favoriteIds: favorites.ids, actions: app.cardActions)
                .padding(.horizontal, -16)
            PrimaryButton(title: L("اعرض كل النتائج (\(total))", "See all matches (\(total))"),
                          height: 48, cornerRadius: 24) { app.openCatalog(filters) }
                .padding(.top, 14)
        }
    }
}

struct QuizRoutineMatches: View {
    @Environment(AppModel.self) private var app
    @Environment(AppRouter.self) private var router

    var body: some View {
        let routines = app.quiz.state.routines
        if !routines.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                Text(L("روتينات تناسبك", "Routines for you")).font(.cairo(20, .bold)).foregroundStyle(Color.ink)
                Text(L("خطوات كاملة صباحًا ومساءً لنفس مشاكل بشرتك.", "Full morning and evening steps for your skin concerns."))
                    .font(.cairo(14)).foregroundStyle(Color.textSecondary)
                VStack(spacing: 12) {
                    ForEach(routines) { routine in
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
}
