import Foundation

/// A BeReal user. Sent down from the mock JSON; consumed by the home feed,
/// post header, avatar bar, etc.
public struct User: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let username: String
    public let displayName: String
    public let isVerified: Bool
    public let avatar: Avatar

    public init(
        id: String,
        username: String,
        displayName: String,
        isVerified: Bool,
        avatar: Avatar
    ) {
        self.id = id
        self.username = username
        self.displayName = displayName
        self.isVerified = isVerified
        self.avatar = avatar
    }
}

/// User avatar — photo URL when available, otherwise initial + palette fallback.
public struct Avatar: Codable, Hashable, Sendable {
    public let url: URL?
    public let initial: String
    public let palette: AvatarPalette

    public init(url: URL? = nil, initial: String, palette: AvatarPalette) {
        self.url = url
        self.initial = String(initial.prefix(1)).uppercased()
        self.palette = palette
    }

    /// `true` when the API sent a photo URL to render instead of the initial chip.
    public var hasPhoto: Bool { self.url != nil }
}

/// Stable palette slots — `DesignSystem` knows how to render each one.
/// Serialized to JSON as the lowercase rawValue (e.g. `"red"`).
public enum AvatarPalette: String, Codable, Hashable, Sendable, CaseIterable {
    case userGreen   // current user default — matches Color.brBrandAvatarGreen
    case red
    case purple
    case orange
    case green
    case blue
    case redDeep
}
