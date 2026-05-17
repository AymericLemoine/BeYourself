import Foundation
import Combine
import Models

/// ViewModel for the Vibe Room detail screen.
///
/// Reads from a pre-fetched `VibeRoom` (handed in by the coordinator when the
/// user taps a carousel card) — there's no extra fetch, the room already
/// carries the friends' BeYourselfs. The state is therefore always `.loaded`
/// from `init`; loading / error / empty cases would only show up if the room
/// detail moved to a dedicated endpoint later.
@MainActor
final class VibeRoomViewModel: ObservableObject {

    @Published private(set) var state: State

    /// The room being displayed. Convenience accessor for the View — saves
    /// switching on `state` for every property read.
    var room: VibeRoom {
        switch self.state { case .loaded(let room): return room }
    }

    private let onClose: () -> Void
    private let onOpenGroupChat: (VibeRoom) -> Void
    private let onOpenDM: (User, VibeRoom) -> Void

    init(
        room: VibeRoom,
        onClose: @escaping () -> Void = {},
        onOpenGroupChat: @escaping (VibeRoom) -> Void = { _ in },
        onOpenDM: @escaping (User, VibeRoom) -> Void = { _, _ in }
    ) {
        self.state = .loaded(room)
        self.onClose = onClose
        self.onOpenGroupChat = onOpenGroupChat
        self.onOpenDM = onOpenDM
    }

    // MARK: - User actions

    func tapClose() { self.onClose() }

    func tapGroupChat() { self.onOpenGroupChat(self.room) }

    func tapDM(_ user: User) { self.onOpenDM(user, self.room) }
}
