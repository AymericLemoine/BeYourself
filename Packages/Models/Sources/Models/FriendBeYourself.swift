import Foundation

/// One friend's BeYourself for today — carries enough payload to render both the
/// Vibe Pulse carousel (vibe + user) and the Vibe Room detail grid
/// (photo + pip + unread-DM badge). The richer `Post` model used by the main
/// feed adds comments, realmojis, etc.; here we keep only what the room
/// screen needs.
public struct FriendBeYourself: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let user: User
    public let vibeId: String
    public let postedAt: Date
    public let photoUrl: URL
    public let pipUrl: URL
    /// Unread direct-message count from this friend — drives the per-tile
    /// badge in the Vibe Room grid. Defaults to 0 so older payloads that
    /// don't carry the field still decode.
    public let unreadDmCount: Int

    public init(
        id: String,
        user: User,
        vibeId: String,
        postedAt: Date,
        photoUrl: URL,
        pipUrl: URL,
        unreadDmCount: Int = 0
    ) {
        self.id = id
        self.user = user
        self.vibeId = vibeId
        self.postedAt = postedAt
        self.photoUrl = photoUrl
        self.pipUrl = pipUrl
        self.unreadDmCount = unreadDmCount
    }

    private enum CodingKeys: String, CodingKey {
        case id, user, vibeId, postedAt, photoUrl, pipUrl, unreadDmCount
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id            = try c.decode(String.self, forKey: .id)
        self.user          = try c.decode(User.self,   forKey: .user)
        self.vibeId        = try c.decode(String.self, forKey: .vibeId)
        self.postedAt      = try c.decode(Date.self,   forKey: .postedAt)
        self.photoUrl      = try c.decode(URL.self,    forKey: .photoUrl)
        self.pipUrl        = try c.decode(URL.self,    forKey: .pipUrl)
        self.unreadDmCount = try c.decodeIfPresent(Int.self, forKey: .unreadDmCount) ?? 0
    }

    /// Convenience — typed vibe resolved from `vibeId`.
    public var vibe: Vibe? { Vibe(rawValue: self.vibeId) }
}
