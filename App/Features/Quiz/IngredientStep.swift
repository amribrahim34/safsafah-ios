import SafsafahCore
import SwiftUI

/// Optional: ingredients to look for or avoid, and allergies.
struct IngredientStep: View {
    let ingredients: [FilterOption]
    @Environment(AppModel.self) private var app
    @State private var avoiding = false
    @State private var query = ""

    private var answers: QuizAnswers { app.quiz.state.answers }
    private var model: QuizModel { app.quiz.model }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            QuizStepTitle(title: L("هل هناك شيء نعرفه عن بشرتك؟", "Anything we should know?"),
                          description: L("اختياري. إذا لم تكن متأكدًا، انتقل مباشرة إلى نتيجتك.",
                                         "Optional. If you're not sure, go straight to your results."))
            tabs
            search
            ingredientChips
            allergies
        }
    }

    private var tabs: some View {
        HStack(spacing: 8) {
            QuizChip(label: counted(L("أبحث عن", "Look for"), answers.preferredIds.count),
                     isSelected: !avoiding, fills: true) { avoiding = false }
            QuizChip(label: counted(L("أتجنب", "Avoid"), answers.avoidedIds.count),
                     isSelected: avoiding, fills: true) { avoiding = true }
        }
    }

    private func counted(_ label: String, _ count: Int) -> String {
        count == 0 ? label : "\(label) (\(count))"
    }

    private var search: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").foregroundStyle(Color.textSecondary)
            TextField(L("ابحث في المكونات", "Search ingredients"), text: $query)
        }
        .outlined()
        .padding(.vertical, 8)
    }

    @ViewBuilder private var ingredientChips: some View {
        let selected = avoiding ? answers.avoidedIds : answers.preferredIds
        let visible = visibleIngredients(ingredients, query: query, selected: selected)
        if visible.isEmpty {
            Text(L("لا يوجد مكون مطابق", "No ingredient matches"))
                .font(.cairo(14)).foregroundStyle(Color.textSecondary)
        }
        FlowLayout {
            ForEach(visible) { ingredient in
                QuizChip(label: ingredient.name(AppLanguage.current() == .ar),
                         isSelected: selected.contains(ingredient.id)) {
                    if avoiding { model.toggleAvoided(ingredient.id) } else { model.togglePreferred(ingredient.id) }
                }
            }
        }
    }

    private var allergies: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L("الحساسية (اختياري)", "Allergies (optional)"))
                .font(.cairo(12)).foregroundStyle(Color.textSecondary)
            TextField(L("مثال: حساسية من العطور", "Example: fragrance sensitivity"),
                      text: Binding(get: { answers.allergies }, set: { model.setAllergies($0) }),
                      axis: .vertical)
                .outlined()
            Text(verbatim: "\(answers.allergies.count)/\(allergiesMax)")
                .font(.cairo(12)).foregroundStyle(Color.textSecondary)
        }
        .padding(.top, 12)
    }
}
