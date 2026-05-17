import Foundation

/// Who can see a BeYourself once it's published.
public enum Audience: String, Codable, CaseIterable, Hashable, Sendable {
    /// Visible to everyone (Discovery feed).
    case everyone
    /// Visible only to the user's friends (default).
    case friends

    /// Toggle convenience used by the publish pill.
    public func toggled() -> Audience {
        self == .friends ? .everyone : .friends
    }

    public var label: String {
        switch self {
        case .everyone: return "Everyone"
        case .friends:  return "My Friends"
        }
    }

    public var sfSymbol: String {
        switch self {
        case .everyone: return "globe"
        case .friends:  return "lock.fill"
        }
    }
}
