import Observation
import SafsafahCore

/// Mirrors the Core quiz so views redraw.
@Observable
final class QuizStore {
    private(set) var state: QuizState
    let model: QuizModel

    @MainActor
    init(model: QuizModel) {
        self.model = model
        state = model.state
        model.onChange = { [weak self] in self?.state = $0 }
    }
}
