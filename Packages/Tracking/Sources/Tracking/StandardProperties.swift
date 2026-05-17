import Foundation

/// Per-app, per-user, per-session properties attached to **every** event
/// before it's handed to providers. Configured once at launch via
/// `Tracker.configure(...)` and mutated on session/identity boundaries
/// through the `Tracker` API (e.g. `Tracker.shared.identify(...)`).
///
/// Mirrors the "Standard properties" table in `04-tracking-plan.md`.
public struct StandardProperties: Sendable, Equatable {
    public var userId: String?
    public var sessionId: String?
    public var appVersion: String?
    public var platform: String
    public var isExperimentVariant: Bool?
    public var experimentId: String?

    public init(
        userId: String? = nil,
        sessionId: String? = nil,
        appVersion: String? = nil,
        platform: String = "ios",
        isExperimentVariant: Bool? = nil,
        experimentId: String? = nil
    ) {
        self.userId = userId
        self.sessionId = sessionId
        self.appVersion = appVersion
        self.platform = platform
        self.isExperimentVariant = isExperimentVariant
        self.experimentId = experimentId
    }

    /// Flattens the struct to the dict shape providers expect. Optional
    /// fields are omitted when nil so we never send `user_id: null`.
    public func asDictionary() -> [String: any Sendable] {
        var dict: [String: any Sendable] = ["platform": self.platform]
        if let userId {
            dict["user_id"] = userId
        }
        if let sessionId {
            dict["session_id"] = sessionId
        }
        if let appVersion {
            dict["app_version"] = appVersion
        }
        if let isExperimentVariant {
            dict["is_experiment_variant"] = isExperimentVariant
        }
        if let experimentId {
            dict["experiment_id"] = experimentId
        }
        return dict
    }

    public static let empty: StandardProperties = .init()
}
