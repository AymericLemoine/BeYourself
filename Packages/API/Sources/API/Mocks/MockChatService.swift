import Foundation
import Models

/// Mock 1:1 chat service backed by `chats.json`. Holds the conversation
/// history in memory so `sendText` / `sendSticker` round-trip back into
/// subsequent `fetchMessages` calls within the same session.
///
/// Friends without a scripted thread return an empty array — the chat view
/// is responsible for rendering an "Aucun message" empty state. Avoids the
/// older "default" fallback which leaked another friend's content into the
/// current thread.
public final class MockChatService: ChatService, @unchecked Sendable {
    private let latency: Duration
    private let fileName: String
    private var conversations: [String: [ChatMessage]] = [:]
    private var loaded: Bool = false
    private let lock = NSLock()

    public init(
        latency: Duration = .milliseconds(120),
        fileName: String = "chats.json"
    ) {
        self.latency = latency
        self.fileName = fileName
    }

    public func fetchMessages(with friendUserId: String) async throws -> [ChatMessage] {
        try await Task.sleep(for: self.latency)
        self.ensureLoaded()
        self.lock.lock()
        defer { self.lock.unlock() }
        return self.conversations[friendUserId] ?? []
    }

    public func sendText(_ body: String, to friendUserId: String) async throws -> ChatMessage {
        try await self.append(.init(
            id: "local-\(UUID().uuidString.prefix(8))",
            isFromMe: true,
            postedAt: Date(),
            type: "text",
            body: body
        ), to: friendUserId)
    }

    public func sendSticker(_ emoji: String, to friendUserId: String) async throws -> ChatMessage {
        try await self.append(.init(
            id: "local-\(UUID().uuidString.prefix(8))",
            isFromMe: true,
            postedAt: Date(),
            type: "sticker",
            body: emoji
        ), to: friendUserId)
    }

    private func append(_ msg: ChatMessage, to friendUserId: String) async throws -> ChatMessage {
        try await Task.sleep(for: self.latency)
        self.ensureLoaded()
        self.lock.lock()
        defer { self.lock.unlock() }
        var thread = self.conversations[friendUserId] ?? []
        thread.append(msg)
        self.conversations[friendUserId] = thread
        return msg
    }

    private func ensureLoaded() {
        self.lock.lock()
        defer { self.lock.unlock() }
        guard !self.loaded else { return }
        do {
            let payload: ChatsPayload = try Bundle.module.decode(self.fileName)
            self.conversations = payload.conversations
            self.loaded = true
        } catch {
            self.conversations = [:]
            self.loaded = true
        }
    }
}

private struct ChatsPayload: Decodable {
    let conversations: [String: [ChatMessage]]
}
