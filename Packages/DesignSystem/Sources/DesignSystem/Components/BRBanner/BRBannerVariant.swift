import Foundation

/// Visual variants for `BRBanner` — matches the Figma Banner set (node 222:3466).
public enum BRBannerVariant: Sendable, CaseIterable {
    case alert
    case vibeAnnouncement

    /// SF Symbol name used to render the banner icon — no asset shipping
    /// required. Renders via `Image(systemName:)`.
    public var systemSymbol: String {
        switch self {
        case .alert:            return "bell.fill"
        case .vibeAnnouncement: return "camera.fill"
        }
    }

    /// Default message copy when the consumer doesn't override it.
    public var defaultMessage: String {
        switch self {
        case .alert:            return "Turn on notifications so you don't miss anything."
        case .vibeAnnouncement: return "Discover your friends' vibes by posting a BeYourself."
        }
    }

    /// Action button label.
    public var actionLabel: String {
        switch self {
        case .alert:            return "Turn on"
        case .vibeAnnouncement: return "Post"
        }
    }
}
