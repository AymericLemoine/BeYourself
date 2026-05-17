import Foundation
import Models

/// Mock impl — reads `friends_beyourselfs.json` and returns today's rooms,
/// sorted by participant count desc (handled inside
/// `VibeRoom.rooms(from:)`).
///
/// The previous "bubble Mélancolie to the top" rule lived here as a
/// `melancolie_warning` boolean; that signal moved to the Care Mode banner
/// (see `CareModeService`) where it's expressed as a richer list of
/// friends in pattern, with their day counts — see
/// `spec-care-mode.md`.
///
/// In production this whole pipeline runs on the server and the client
/// just renders `GET /vibe-rooms/today` as-is.
public final class MockVibeRoomsService: VibeRoomsService {
    private let latency: Duration
    private let fileName: String

    public init(
        latency: Duration = .milliseconds(200),
        fileName: String = "friends_beyourselfs.json"
    ) {
        self.latency = latency
        self.fileName = fileName
    }

    public func fetchActiveRooms() async throws -> [VibeRoom] {
        try await Task.sleep(for: self.latency)
        let payload: FriendsBeYourselfsPayload = try Bundle.module.decode(self.fileName)
        return VibeRoom.rooms(
            from: payload.today,
            unreadByVibe: payload.unreadByVibe ?? [:]
        )
    }
}

private struct FriendsBeYourselfsPayload: Decodable {
    let today: [FriendBeYourself]
    let unreadByVibe: [String: Int]?
}
