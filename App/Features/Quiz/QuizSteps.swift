import SafsafahCore
import SwiftUI

struct SkinTypeStep: View {
    let types: [FilterOption]
    @Environment(AppModel.self) private var app

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            QuizStepTitle(title: L("ما نوع بشرتك؟", "What's your skin type?"),
                          description: L("اختر الأقرب لبشرتك", "Pick the one that fits best"))
            VStack(spacing: 10) {
                ForEach(types) { type in
                    QuizChoice(label: type.name(AppLanguage.current() == .ar),
                               isSelected: app.quiz.state.answers.skinTypeId == type.id) {
                        app.quiz.model.selectSkinType(type.id)
                    }
                }
            }
        }
    }
}

/// Concerns two to a row, both cards as tall as the taller one.
struct ConcernStep: View {
    let concerns: [FilterOption]
    @Environment(AppModel.self) private var app

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            QuizStepTitle(title: L("ما هي مشاكل بشرتك الأساسية؟", "What are your main skin concerns?"),
                          description: L("اختر كل ما ينطبق عليك", "Choose everything that applies"))
            Grid(horizontalSpacing: 10, verticalSpacing: 10) {
                ForEach(Array(stride(from: 0, to: concerns.count, by: 2)), id: \.self) { start in
                    GridRow {
                        ForEach(concerns[start..<min(start + 2, concerns.count)]) { choice($0) }
                        if start + 1 == concerns.count { Color.clear.gridCellUnsizedAxes(.vertical) }
                    }
                }
            }
        }
    }

    private func choice(_ concern: FilterOption) -> some View {
        QuizChoice(label: concern.name(AppLanguage.current() == .ar),
                   isSelected: app.quiz.state.answers.concernIds.contains(concern.id)) {
            app.quiz.model.toggleConcern(concern.id)
        }
    }
}
