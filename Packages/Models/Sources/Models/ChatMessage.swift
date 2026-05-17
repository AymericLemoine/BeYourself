import Foundation

/// One message in a 1:1 Vibe Room chat (`R6` per the spec). Messages are
/// ephemeral — they expire 24h after `postedAt`. We store the raw `type` +
/// `body` so the wire format stays flat / easy to evolve; `kind` is the
/// typed view consumers should switch on.
public struct ChatMessage: Identifiable, Codable, Hashable, Sendable {
    public let id: String
    /// `true` when the current user sent the message. The mock JSON sets this
    /// per-row; production would derive it by comparing `sender_id` to "me".
    public let isFromMe: Bool
    public let postedAt: Date
    /// Discriminator: `"text"`, `"sticker"`, or `"system"`.
    public let type: String
    /// Payload. For `text` and `system`: the rendered string. For `sticker`:
    /// the emoji (V1 MVP uses native emoji; V2 will swap to illustration
    /// asset names — same field).
    public let body: String

    public init(
        id: String,
        isFromMe: Bool,
        postedAt: Date,
        type: String,
        body: String
    ) {
        self.id = id
        self.isFromMe = isFromMe
        self.postedAt = postedAt
        self.type = type
        self.body = body
    }

    public enum Kind: Equatable, Sendable {
        case text(String)
        case sticker(String)
        case system(String)
    }

    /// Typed payload — switch on this in views.
    public var kind: Kind {
        switch self.type {
        case "sticker": return .sticker(self.body)
        case "system":  return .system(self.body)
        default:        return .text(self.body)
        }
    }

    /// Messages auto-expire 24h after they're posted (spec §1.1 — éphémérité).
    public var expiresAt: Date {
        self.postedAt.addingTimeInterval(24 * 60 * 60)
    }
}
