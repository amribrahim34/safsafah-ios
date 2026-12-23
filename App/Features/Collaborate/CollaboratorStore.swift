import Observation
import SafsafahCore

/// Mirrors the Core collaborator flow so views redraw.
@Observable
final class CollaboratorStore {
    private(set) var state: CollaboratorState
    private let flow: CollaboratorFlow

    @MainActor
    init(flow: CollaboratorFlow) {
        self.flow = flow
        state = flow.state
        flow.onChange = { [weak self] in self?.state = $0 }
    }

    @MainActor func load() async { await flow.load() }
    @MainActor func reset() { flow.reset() }
    /// Called while typing, so it must not wait for a later turn.
    @MainActor func set(_ field: ApplicationField, _ value: String) { flow.set(field, value) }
    func submit() { Task { @MainActor in await flow.submit() } }
}
