import Foundation
import DesignSystem
import Models

/// Presentation model for one card in the Vibe Pulse carousel. Bridges
/// the domain `VibeRoom` (User array) to what `BRVibeRoomCard` expects
/// (already-resolved `BRAvatarInitial` chips + a total count).
struct VibeRoomDisplayViewModel: Identifiable, Sendable {
    let id: String
    let vibe: Vibe
    let avatars: [BRAvatarInitial]
    let totalFriends: Int

    init(room: VibeRoom) {
        self.id = room.id
        self.vibe = room.vibe
        self.avatars = room.participants.prefix(3).map(\.avatar.brFallback)
        self.totalFriends = room.participants.count
    }
}
