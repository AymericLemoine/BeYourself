import Foundation
import OSLog

/// Default `TrackingProvider` — logs each event to the unified logging
/// system (`os.Logger`). Suitable for local development + the case study
/// scope where no real analytics backend is wired in.
///
/// To replace with a real vendor (Mixpanel, Amplitude, …) at app startup:
///
/// ```swift
/// Tracker.shared.configure(
///     providers: [MixpanelProvider(token: "..."), LogTrackingProvider()],
///     standardProperties: ...
/// )
/// ```
public struct LogTrackingProvider: TrackingProvider {
    private let logger: Logger

    public init(subsystem: String = "com.beyourself.tracking", category: String = "events") {
        self.logger = Logger(subsystem: subsystem, category: category)
    }

    public func send(_ payload: TrackingPayload) {
        // Sort keys so log output is stable + diffable.
        let body = payload.properties
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: ", ")
        self.logger.info("\(payload.name, privacy: .public) { \(body, privacy: .public) }")
    }

    public func identify(userId: String?) {
        self.logger.info("identify(user_id=\(userId ?? "nil", privacy: .public))")
    }

    public func reset() {
        self.logger.info("reset()")
    }
}
