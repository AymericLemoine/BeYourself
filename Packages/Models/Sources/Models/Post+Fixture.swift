import Foundation

#if DEBUG
public extension Post {
    static func fixture(
        id: String = "post-001",
        user: User = .fixture(),
        photoUrl: URL = URL(string: "https://picsum.photos/seed/anyme-beyourself/800/1066")!,
        pipUrl: URL = URL(string: "https://picsum.photos/seed/anyme-selfie/240/320")!,
        postedAt: Date = ISO8601DateFormatter().date(from: "2026-05-15T10:08:00Z")!,
        vibeId: String? = "chill",
        realmojiAvatars: [URL] = [
            URL(string: "https://picsum.photos/seed/marie-realmoji/48/48")!,
            URL(string: "https://picsum.photos/seed/thomas-realmoji/48/48")!,
            URL(string: "https://picsum.photos/seed/lena-realmoji/48/48")!,
        ],
        realmojiCount: Int = 8549,
        commentsCount: Int = 250,
        comments: [Comment] = [
            Comment(username: "marie", text: "trop beau ce moment 😍"),
            Comment(username: "thomas_x", text: "haha la PIP"),
        ]
    ) -> Post {
        Post(
            id: id,
            user: user,
            photoUrl: photoUrl,
            pipUrl: pipUrl,
            postedAt: postedAt,
            vibeId: vibeId,
            realmojiAvatars: realmojiAvatars,
            realmojiCount: realmojiCount,
            commentsCount: commentsCount,
            comments: comments
        )
    }
}
#endif
