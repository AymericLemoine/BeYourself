import Foundation
import Models

/// Reads the active Vibe Rooms for today — the carousel data source on the
/// home feed. In a real backend this would be a server-precomputed list
/// (`GET /vibe-rooms/today`); the mock derives it from a friends-beyourselfs
/// JSON dump on the client.
public protocol VibeRoomsService: Sendable {
    /// Active rooms today. Only vibes with ≥ `VibeRoom.minimumParticipants`
    /// (3) friends appear. Sorted most-active first.
    func fetchActiveRooms() async throws -> [VibeRoom]
}
