import Foundation

/// Ephemeral 24h grouping of friends who tagged the same vibe today.
/// A room exists when **3 or more distinct friends** share the vibe — that's
/// the minimum population for the carousel card to appear on the home feed.
///
/// The room carries the raw `FriendBeReal` array (not just users) so the
/// detail screen can render the photo grid without a second round-trip. The
/// `members` computed property collapses multiple BeReals from the same
/// friend (BeReal du jour + Bonus BeReals) into one entry per friend — see
/// the multi-BeReals spec.
public struct VibeRoom: Identifiable, Hashable, Sendable {
    public static let minimumParticipants: Int = 3

    public let vibe: Vibe
    public let bereals: [FriendBeReal]
    /// Unread group-chat messages for this room. Defaults to 0 — populated
    /// by the service from the backend payload.
    public let unreadMessageCount: Int

    public init(vibe: Vibe, bereals: [FriendBeReal], unreadMessageCount: Int = 0) {
        self.vibe = vibe
        self.bereals = bereals
        self.unreadMessageCount = unreadMessageCount
    }

    /// Stable identity for SwiftUI — one room per vibe at any time.
    public var id: String { self.vibe.rawValue }

    /// One entry per distinct friend, ordered by their **latest** contribution
    /// (most recent first). Drives the R1 grid.
    public var members: [VibeRoomMember] {
        let grouped = Dictionary(grouping: self.bereals) { $0.user.id }
        let members = grouped.values.map {
            VibeRoomMember(user: $0.first!.user, bereals: $0)
        }
        return members.sorted { $0.latest.postedAt > $1.latest.postedAt }
    }

    /// Distinct friends in the room — one entry per user even if they posted
    /// multiple BeReals. Used for the "X amis" counter.
    public var participants: [User] { self.members.map(\.user) }

    /// Compute the rooms that should be displayed from a raw list of friend
    /// BeReals. Groups by vibe, filters to populations ≥ `minimumParticipants`
    /// **distinct friends** (per spec §1.2 — a re-poster doesn't inflate the
    /// count), and sorts most-active first.
    ///
    /// The persistence / priority signal (e.g. "Mélancolie has been the
    /// dominant vibe for 3 days") is **not** computed here — it ships on the
    /// payload as a flag (see `MockVibeRoomsService`). Keeping the
    /// client-side logic to a simple group-and-filter mirrors what a
    /// production endpoint would return.
    public static func rooms(
        from friendBeReals: [FriendBeReal],
        unreadByVibe: [String: Int] = [:]
    ) -> [VibeRoom] {
        let grouped = Dictionary(grouping: friendBeReals) { $0.vibeId }
        var rooms: [VibeRoom] = []
        for (vibeId, friends) in grouped {
            let distinctUsers = Set(friends.map(\.user.id))
            guard distinctUsers.count >= minimumParticipants,
                  let vibe = Vibe(rawValue: vibeId)
            else { continue }
            rooms.append(VibeRoom(
                vibe: vibe,
                bereals: friends,
                unreadMessageCount: unreadByVibe[vibeId, default: 0]
            ))
        }
        rooms.sort { $0.participants.count > $1.participants.count }
        return rooms
    }
}
