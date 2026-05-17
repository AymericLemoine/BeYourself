import Foundation

/// A BeYourself post in the feed. `vibeId` matches the lowercase rawValue of the
/// `DesignSystem.Vibe` enum (e.g. `"chill"`, `"hype"`); `nil` when the user
/// didn't tag a vibe. The app layer resolves it to a UI vibe at render time.
///
/// Property names use camelCase (not capitalized acronyms) so they round-trip
/// cleanly with `JSONDecoder`'s `.convertFromSnakeCase` strategy.
public struct Post: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let user: User
    public let photoUrl: URL
    public let pipUrl: URL
    public let postedAt: Date
    public let vibeId: String?
    public let realmojiAvatars: [URL]
    public let realmojiCount: Int
    public let commentsCount: Int
    public let comments: [Comment]

    public init(
        id: String,
        user: User,
        photoUrl: URL,
        pipUrl: URL,
        postedAt: Date,
        vibeId: String? = nil,
        realmojiAvatars: [URL] = [],
        realmojiCount: Int = 0,
        commentsCount: Int = 0,
        comments: [Comment] = []
    ) {
        self.id = id
        self.user = user
        self.photoUrl = photoUrl
        self.pipUrl = pipUrl
        self.postedAt = postedAt
        self.vibeId = vibeId
        self.realmojiAvatars = realmojiAvatars
        self.realmojiCount = realmojiCount
        self.commentsCount = commentsCount
        self.comments = comments
    }
}
