import Foundation

/// Single entry point for the rest of the app. Used from features as
/// `Tracker.shared.track(.vibePickerOpened())`.
/// Configure at app launch:
///
/// ```swift
/// Tracker.shared.configure(
///     providers: [LogTrackingProvider()],
///     standardProperties: StandardProperties(
///         appVersion: Bundle.main.shortVersion,
///         platform: "ios"
///     )
/// )
/// ```
///
/// Thread safety: internal state is guarded by a lock so any actor /
/// thread can call `track(_:)` without ceremony. The lock is held for
/// the duration of the fan-out; providers that need to do real I/O
/// (HTTP, disk) should hop to a background queue inside their own
/// `send(_:)` rather than block this call site.
public final class Tracker: @unchecked Sendable {

    /// Shared singleton. App code should use this; tests can construct
    /// dedicated instances via the public initializer instead.
    public static let shared = Tracker()

    private let lock = NSLock()
    private var providers: [any TrackingProvider]
    private var standardProperties: StandardProperties

    public init(
        providers: [any TrackingProvider] = [LogTrackingProvider()],
        standardProperties: StandardProperties = .empty
    ) {
        self.providers = providers
        self.standardProperties = standardProperties
    }

    // MARK: - Configuration

    /// Replaces the provider list and base properties. Typically called
    /// once from the app entry point.
    public func configure(
        providers: [any TrackingProvider],
        standardProperties: StandardProperties
    ) {
        self.lock.lock(); defer { self.lock.unlock() }
        self.providers = providers
        self.standardProperties = standardProperties
    }

    /// Mutates only the standard-properties bag (e.g. session rotation,
    /// experiment assignment change). Providers stay the same.
    public func updateStandardProperties(_ mutate: (inout StandardProperties) -> Void) {
        self.lock.lock()
        defer { self.lock.unlock() }
        mutate(&self.standardProperties)
    }

    // MARK: - Identity

    /// Forwards identity changes to every provider that opts in.
    public func identify(userId: String?) {
        self.lock.lock()
        let providers = self.providers
        self.standardProperties.userId = userId
        self.lock.unlock()
        providers.forEach { $0.identify(userId: userId) }
    }

    /// Clears identity across providers (logout / account switch).
    public func reset() {
        self.lock.lock()
        let providers = self.providers
        self.standardProperties = .empty
        self.lock.unlock()
        providers.forEach { $0.reset() }
    }

    // MARK: - Tracking

    /// Fan out one event to every registered provider.
    public func track(_ event: AnalyticsEvent) {
        let payload = self.payload(for: event)
        self.lock.lock()
        let providers = self.providers
        self.lock.unlock()
        providers.forEach { $0.send(payload) }
    }

    // MARK: - Internals

    /// Merges the per-event properties on top of the standard ones.
    /// Per-event keys win on collisions — the contract is "events can
    /// override defaults if they ever need to".
    func payload(for event: AnalyticsEvent) -> TrackingPayload {
        self.lock.lock()
        var properties = self.standardProperties.asDictionary()
        self.lock.unlock()
        for (key, value) in event.properties { properties[key] = value }
        return TrackingPayload(name: event.name, properties: properties)
    }
}
