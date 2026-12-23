import SafsafahCore
import SwiftUI

struct QuizScreen: View {
    @Environment(AppModel.self) private var app

    private var state: QuizState { app.quiz.state }
    private var model: QuizModel { app.quiz.model }

    var body: some View {
        VStack(spacing: 0) {
            ChromeScrollView {
                page
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            // Each step and the results start from the top.
            .id("\(state.step)-\(state.showResults)")
            if state.options != nil && !state.showResults { QuizNavigationBar() }
        }
        .background(Color.white)
        .task { await model.loadOptions() }
    }

    @ViewBuilder private var page: some View {
        if let options = state.options {
            if state.showResults {
                QuizResultsView(options: options)
            } else {
                question(options)
            }
        } else if state.loadFailed {
            MessageWithAction(message: L("تعذر تحميل الأسئلة", "We couldn't load the questions"),
                              action: L("حاول مرة أخرى", "Try again")) {
                Task { await model.loadOptions() }
            }
        } else {
            VStack(spacing: 12) {
                ProgressView()
                Text(L("جاري تحميل الأسئلة...", "Loading the questions..."))
                    .font(.cairo(14)).foregroundStyle(Color.textSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(48)
        }
    }

    private func question(_ options: QuizOptions) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if state.step == 0 { QuizIntro() }
            QuizProgress(step: state.step) { model.goToStep($0) }
            switch state.step {
            case 0: SkinTypeStep(types: options.skinTypes)
            case 1: ConcernStep(concerns: options.concerns)
            default: IngredientStep(ingredients: options.ingredients)
            }
        }
    }
}
