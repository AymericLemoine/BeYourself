import Foundation
import API
import Models

/// Tiny constructors used across the test suite.
/// Keeps test files focused on assertions rather than payload boilerplate.
enum FeatureTestHelper {

    // MARK: - Users

    static let alice = User(
        id: "user-alice",
        username: "alice",
        isVerified: false,
        avatar: Avatar(initial: "A", palette: .red)
    )

    static let bob = User(
        id: "user-bob",
        username: "bob",
        isVerified: true,
        avatar: Avatar(initial: "B", palette: .blue)
    )

    // MARK: - Posts

    static func post(
        id: String = "post-1",
        user: User = FeatureTestHelper.alice,
        vibeId: String? = "evasion",
        realmojiCount: Int = 0,
        commentsCount: Int = 0,
        comments: [Comment] = []
    ) -> Post {
        Post(
            id: id,
            user: user,
            photoUrl: URL(string: "https://example.com/photo.jpg")!,
            pipUrl: URL(string: "https://example.com/pip.jpg")!,
            postedAt: Date(timeIntervalSinceNow: -3600),
            vibeId: vibeId,
            realmojiAvatars: [],
            realmojiCount: realmojiCount,
            commentsCount: commentsCount,
            comments: comments
        )
    }

    // MARK: - My BeYourself

    static func myBeYourself(at offset: TimeInterval = -3600) -> MyBeYourself {
        MyBeYourself(
            id: "mine-\(Int.random(in: 1...9999))",
            photoUrl: URL(string: "https://example.com/me.jpg")!,
            pipUrl: URL(string: "https://example.com/me-pip.jpg")!,
            postedAt: Date(timeIntervalSinceNow: offset),
            vibeId: "chill",
            audience: .friends
        )
    }

    static func myFeed(hasPostedToday: Bool) -> MyFeed {
        // `hasPostedToday()` returns true iff the latest BeYourself is in the
        // same calendar day as `now`. We bake that in with a small offset.
        let offset: TimeInterval = hasPostedToday ? -60 : -(60 * 60 * 24 * 3)
        let me = User(
            id: "user-me",
            username: "me",
            isVerified: true,
            avatar: Avatar(initial: "M", palette: .userGreen)
        )
        return MyFeed(user: me, beyourselfs: [FeatureTestHelper.myBeYourself(at: offset)])
    }

    // MARK: - Friend BeYourselfs + Vibe Rooms

    static func friendBeYourself(
        id: String = "fb-1",
        user: User = FeatureTestHelper.alice,
        vibe: Vibe = .evasion,
        unreadDmCount: Int = 0
    ) -> FriendBeYourself {
        FriendBeYourself(
            id: id,
            user: user,
            vibeId: vibe.rawValue,
            postedAt: Date(timeIntervalSinceNow: -3600),
            photoUrl: URL(string: "https://example.com/f.jpg")!,
            pipUrl: URL(string: "https://example.com/f-pip.jpg")!,
            unreadDmCount: unreadDmCount
        )
    }

    /// 3-friend room with the given vibe. Population sits at the minimum
    /// for `VibeRoom.rooms(from:)` to yield a non-nil entry.
    static func room(vibe: Vibe = .evasion, friends: Int = 3) -> VibeRoom {
        let beyourselfs = (0..<friends).map { i in
            FeatureTestHelper.friendBeYourself(
                id: "fb-\(i)",
                user: User(
                    id: "user-\(i)",
                    username: "u\(i)",
                    isVerified: false,
                    avatar: Avatar(initial: "U", palette: .red)
                ),
                vibe: vibe
            )
        }
        return VibeRoom(vibe: vibe, beyourselfs: beyourselfs)
    }

    // MARK: - Care Mode

    static func friendInPattern(_ user: User = FeatureTestHelper.alice, days: Int = 3) -> FriendInCarePattern {
        FriendInCarePattern(user: user, daysInPattern: days)
    }

    // MARK: - Chat

    static func textMessage(
        id: String = "m",
        isFromMe: Bool = false,
        body: String = "hi"
    ) -> ChatMessage {
        ChatMessage(
            id: id,
            isFromMe: isFromMe,
            postedAt: Date(),
            type: "text",
            body: body
        )
    }

    static func stickerMessage(id: String = "s", isFromMe: Bool = true, body: String = "heart.fill") -> ChatMessage {
        ChatMessage(id: id, isFromMe: isFromMe, postedAt: Date(), type: "sticker", body: body)
    }

    // MARK: - Errors

    enum TestError: Error, Equatable { case boom }
}
