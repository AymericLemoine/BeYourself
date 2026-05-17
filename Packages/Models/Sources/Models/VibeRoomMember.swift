import Foundation

/// One friend's slot inside a Vibe Room — collapses all of that friend's
/// BeReals tagged with this vibe (BeReal du jour + Bonus BeReals) into a
/// single entry rendered as one card in the R1 grid.
///
/// Counting rule (per spec §1.2): "X amis dans la vibe" counts distinct
/// friends, not raw BeReal entries — a hyperactive friend who re-posts
/// can't artificially inflate the room population.
///
/// The card in the grid renders the **most recent** BeReal (`latest`)
/// and overlays a `+N` badge when `additionalCount > 0`. R3 fullscreen
/// then walks `bereals` chronologically ascending (oldest → newest).
public struct VibeRoomMember: Identifiable, Hashable, Sendable {
    public let user: User
    /// All of this member's BeReals for this vibe, sorted ascending by
    /// `postedAt` (oldest first). Always non-empty.
    public let bereals: [FriendBeReal]

    public init(user: User, bereals: [FriendBeReal]) {
        precondition(!bereals.isEmpty, "VibeRoomMember requires at least one BeReal")
        self.user = user
        self.bereals = bereals.sorted { $0.postedAt < $1.postedAt }
    }

    public var id: String { self.user.id }

    /// The BeReal shown on the R1 card — most recent contribution.
    public var latest: FriendBeReal { self.bereals.last! }

    /// Number of *additional* BeReals beyond the latest one — feeds the
    /// "+N" badge in the grid (capped to 4 at the view layer).
    public var additionalCount: Int { max(0, self.bereals.count - 1) }

    /// Sum of unread DMs across all of this member's BeReals — driving
    /// the per-tile unread badge in the room grid.
    public var unreadDmCount: Int {
        self.bereals.map(\.unreadDmCount).reduce(0, +)
    }
}
