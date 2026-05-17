import Foundation

/// One friend currently in "Pattern Mélancolie" — i.e. tagged Mélancolie
/// 3+ times in the last 7 days, or 2 consecutive days. The detection
/// happens server-side; the client just renders the resulting list of
/// friends in the Care Mode banner on the home feed.
public struct FriendInCarePattern: Identifiable, Codable, Hashable, Sendable {
    public let user: User
    /// Number of days the friend has been in pattern. Surfaced in the
    /// CM4 friends sheet ("3 days in this softer mood").
    public let daysInPattern: Int

    public init(user: User, daysInPattern: Int) {
        self.user = user
        self.daysInPattern = daysInPattern
    }

    public var id: String { self.user.id }
}

/// Server-pushed Care Mode signal for the current user. Holds the list of
/// the user's friends currently in Pattern Mélancolie, filtered by the
/// rules described in `spec-care-mode.md` §2.2 (bidirectional friends,
/// recent interactions, active on BeYourself). Empty when no friend is in
/// pattern — the banner hides itself.
public struct CareModeSignal: Codable, Hashable, Sendable {
    public let friendsInPattern: [FriendInCarePattern]

    public init(friendsInPattern: [FriendInCarePattern] = []) {
        self.friendsInPattern = friendsInPattern
    }

    public var isEmpty: Bool { self.friendsInPattern.isEmpty }
}
