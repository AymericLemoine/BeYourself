import Foundation

/// A BeYourself posted by the current user. Server-stamped: `id` and `postedAt`
/// are assigned by the backend (or our mock service); the rest comes from
/// the publish draft.
public struct MyBeYourself: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    public let photoUrl: URL
    public let pipUrl: URL
    public let postedAt: Date
    public let vibeId: String?
    public let audience: Audience

    public init(
        id: String,
        photoUrl: URL,
        pipUrl: URL,
        postedAt: Date,
        vibeId: String? = nil,
        audience: Audience = .friends
    ) {
        self.id = id
        self.photoUrl = photoUrl
        self.pipUrl = pipUrl
        self.postedAt = postedAt
        self.vibeId = vibeId
        self.audience = audience
    }

    /// Convenience — typed vibe resolved from `vibeId`.
    public var vibe: Vibe? {
        guard let vibeId else { return nil }
        return Vibe(rawValue: vibeId)
    }
}

/// Snapshot of the current user + their BeYourself history. Matches the shape
/// of `me.json`.
public struct MyFeed: Codable, Hashable, Sendable {
    public let user: User
    public var beyourselfs: [MyBeYourself]

    public init(user: User, beyourselfs: [MyBeYourself]) {
        self.user = user
        self.beyourselfs = beyourselfs
    }

    /// `true` if the user has already posted today (used by the publish CTA
    /// to enable / disable + by the feed-injection logic).
    public func hasPostedToday(now: Date = Date(), calendar: Calendar = .current) -> Bool {
        guard let latest = self.beyourselfs.first else { return false }
        return calendar.isDate(latest.postedAt, inSameDayAs: now)
    }

    /// The BeYourself posted today, if any.
    public func todaysBeYourself(now: Date = Date(), calendar: Calendar = .current) -> MyBeYourself? {
        guard let latest = self.beyourselfs.first,
              calendar.isDate(latest.postedAt, inSameDayAs: now)
        else { return nil }
        return latest
    }
}
