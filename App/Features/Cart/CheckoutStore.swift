import Observation
import SafsafahCore

/// Mirrors the Core checkout flow so views redraw.
@Observable
final class CheckoutStore {
    private(set) var state: CheckoutState
    private let flow: CheckoutFlow

    @MainActor
    init(flow: CheckoutFlow) {
        self.flow = flow
        state = flow.state
        flow.onChange = { [weak self] in self?.state = $0 }
    }

    @MainActor var savedCode: String { flow.savedCode }

    func cartChanged() { Task { @MainActor in flow.cartChanged() } }
    @MainActor func sessionChanged() async { await flow.sessionChanged() }
    @MainActor func begin() async { await flow.begin() }
    @MainActor func loadPoints() async { await flow.loadPoints() }
    func reset() { Task { @MainActor in flow.reset() } }
    func toggleUsePoints() { Task { @MainActor in flow.setUsePoints(!flow.state.usePoints) } }
    func applyPromo(_ code: String) { Task { @MainActor in await flow.applyPromo(code) } }
    func removePromo() { Task { @MainActor in await flow.removePromo() } }

    func placeOrder(name: String, address: String, phone: String, notes: String) {
        Task { @MainActor in await flow.placeOrder(name: name, address: address, phone: phone, notes: notes) }
    }
}
