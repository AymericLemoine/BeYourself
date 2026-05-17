import Foundation

/// One friend's slot inside a Vibe Room — collapses all of that friend's
/// BeYourselfs tagged with this vibe (BeYourself du jour + Bonus BeYourselfs) into a
/// single entry rendered as one card in the R1 grid.
///
/// Counting rule (per spec §1.2): "X amis dans la vibe" counts distinct
/// friends, not raw BeYourself entries — a hyperactive friend who re-posts
/// can't artificially inflate the room population.
///
/// The card in the grid renders the **most recent** BeYourself (`latest`)
/// and overlays a `+N` badge when `additionalCount > 0`. R3 fullscreen
/// then walks `beyourselfs` chronologically ascending (oldest → newest).
public struct VibeRoomMember: Identifiable, Hashable, Sendable {
    public let user: User
    /// All of this member's BeYourselfs for this vibe, sorted ascending by
    /// `postedAt` (oldest first). Always non-empty.
    public let beyourselfs: [FriendBeYourself]

    public init(user: User, beyourselfs: [FriendBeYourself]) {
        precondition(!beyourselfs.isEmpty, "VibeRoomMember requires at least one BeYourself")
        self.user = user
        self.beyourselfs = beyourselfs.sorted { $0.postedAt < $1.postedAt }
    }

    public var id: String { self.user.id }

    /// The BeYourself shown on the R1 card — most recent contribution.
    public var latest: FriendBeYourself { self.beyourselfs.last! }

    /// Number of *additional* BeYourselfs beyond the latest one — feeds the
    /// "+N" badge in the grid (capped to 4 at the view layer).
    public var additionalCount: Int { max(0, self.beyourselfs.count - 1) }

    /// Sum of unread DMs across all of this member's BeYourselfs — driving
    /// the per-tile unread badge in the room grid.
    public var unreadDmCount: Int {
        self.beyourselfs.map(\.unreadDmCount).reduce(0, +)
    }
}
