import Foundation
import Combine
import API
import Models

/// 1:1 Vibe Room chat ViewModel
///
/// Each instance is scoped to **one friend** within **one vibe** — the
/// vibe drives the color theme (header pill, sent bubbles, sticker
/// toggle, sticker drawer) and the friend drives the conversation
/// loaded from the service.
@MainActor
final class Chat1to1ViewModel: ObservableObject {

    @Published private(set) var state: State = .idle
    @Published var draft: String = ""
    @Published var isStickerDrawerOpen: Bool = false

    let friend: User
    let vibe: Vibe
    /// `true` when the chat is the whole Vibe Room group (not a 1:1).
    /// Drives header chrome (vibe icon vs. friend avatar, online dot
    /// hidden) — the message-list / input-bar surfaces stay the same.
    let isGroup: Bool

    private let chatService: ChatService
    private let onClose: () -> Void

    init(
        friend: User,
        vibe: Vibe,
        chatService: ChatService,
        isGroup: Bool = false,
        onClose: @escaping () -> Void = {}
    ) {
        self.friend = friend
        self.vibe = vibe
        self.isGroup = isGroup
        self.chatService = chatService
        self.onClose = onClose
    }

    // MARK: - Loading

    func load() async {
        if case .loaded = self.state { return }
        self.state = .loading
        do {
            let msgs = try await self.chatService.fetchMessages(with: self.friend.id)
            self.state = .loaded(msgs)
        } catch {
            self.state = .error(error.localizedDescription)
        }
    }

    // MARK: - Send

    func send() async {
        let trimmed = self.draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        self.draft = ""
        await self.appending {
            try await self.chatService.sendText(trimmed, to: self.friend.id)
        }
    }

    func sendSticker(_ emoji: String) async {
        await self.appending {
            try await self.chatService.sendSticker(emoji, to: self.friend.id)
        }
    }

    private func appending(_ op: () async throws -> ChatMessage) async {
        do {
            let new = try await op()
            if case .loaded(var current) = self.state {
                current.append(new)
                self.state = .loaded(current)
            }
        } catch {
            // V1: swallow — production would surface a transient banner.
        }
    }

    // MARK: - Actions

    func tapClose()           { self.onClose() }
    func toggleStickerDrawer() { self.isStickerDrawerOpen.toggle() }
    func tapCamera()           {}  // V1 stub
    func tapMicHold()          {}  // V1 stub
}
