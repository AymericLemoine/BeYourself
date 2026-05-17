import Foundation
import Models

/// 1:1 chat service for the Vibe Room. One conversation per friend, scoped
/// to today's vibe — messages auto-expire 24h after posting (spec §1.1).
public protocol ChatService: Sendable {
    /// Fetch the message history for the conversation with `friendUserId`.
    /// Returns chronologically ordered (oldest → newest).
    func fetchMessages(with friendUserId: String) async throws -> [ChatMessage]

    /// Send a text message. Returns the newly stored message (with backend-
    /// assigned id + timestamp).
    func sendText(_ body: String, to friendUserId: String) async throws -> ChatMessage

    /// Send a sticker (emoji or — V2 — illustration name).
    func sendSticker(_ emoji: String, to friendUserId: String) async throws -> ChatMessage
}
