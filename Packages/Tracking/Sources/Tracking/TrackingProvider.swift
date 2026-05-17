import Foundation

/// One destination for analytics events — typically a vendor SDK like
/// Mixpanel, Amplitude, Segment, or our internal log endpoint. Multiple
/// providers can be registered on the `Tracker`; every event fans out to
/// each of them.
///
/// Conformances must be `Sendable` so the singleton can dispatch to them
/// across actor boundaries safely.
public protocol TrackingProvider: Sendable {
    /// Send a fully-resolved event payload. `properties` already includes
    /// the merge of standard + per-event properties.
    func send(_ payload: TrackingPayload)

    /// Optional — providers that support identity bookkeeping (Mixpanel
    /// `identify`, Amplitude `setUserId`) override this. Default no-op so
    /// log-only / fire-and-forget providers don't have to implement it.
    func identify(userId: String?)

    /// Optional — clears identity (logout / account switch).
    func reset()
}

public extension TrackingProvider {
    func identify(userId: String?) {}
    func reset() {}
}

/// Resolved event payload handed to providers. Distinct from
/// `AnalyticsEvent` so providers don't depend on the enum: they just see
/// a name + a flat property bag, which is what every analytics SDK
/// ultimately wants (Mixpanel: `[String: Any]`, Amplitude: `[String: Any]`,
/// Segment: `[String: Any]`, …).
public struct TrackingPayload: Sendable {
    public let name: String
    public let properties: [String: any Sendable]
    /// Wall-clock timestamp when `Tracker` accepted the event. Providers
    /// usually stamp their own server-side time too, but having a
    /// client-side timestamp is useful for offline-batch flushing.
    public let timestamp: Date

    public init(
        name: String,
        properties: [String: any Sendable],
        timestamp: Date = Date()
    ) {
        self.name = name
        self.properties = properties
        self.timestamp = timestamp
    }
}
