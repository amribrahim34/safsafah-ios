/// A service that receives the events. Add one to report somewhere new.
public protocol AnalyticsSink: AnyObject {
    func send(_ event: AnalyticsEvent)
    func identify(userId: Int)
    func reset()
}

/// The one place the app reports shopper actions; with no sinks it does nothing.
public final class Analytics {
    private let sinks: [AnalyticsSink]

    public init(_ sinks: [AnalyticsSink] = []) { self.sinks = sinks }

    public func track(_ event: AnalyticsEvent?) {
        guard let event else { return }
        sinks.forEach { $0.send(event) }
    }

    public func identify(userId: Int) { sinks.forEach { $0.identify(userId: userId) } }
    public func reset() { sinks.forEach { $0.reset() } }
}
