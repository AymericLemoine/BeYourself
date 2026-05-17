import SwiftUI
import Models

/// One message rendered in a 1:1 Vibe Room chat. Supports the 3 kinds from
/// the spec §4.2:
/// - `text(received)`  — dark grey bubble, regular weight, tail bottom-left
/// - `text(sent)`      — vibe-tinted bubble, medium weight black text,
///                       tail bottom-right
/// - `sticker`         — no chrome, large icon aligned to the sender's side.
///                       The payload is either an **emoji glyph** (e.g.
///                       `"☕"`) or an **SF Symbol name** (e.g.
///                       `"heart.fill"`). The bubble picks the renderer
///                       based on the payload: leading-Latin-letter →
///                       SF Symbol image, otherwise emoji `Text`. Lets a
///                       single mock payload survive devices whose emoji
///                       font is missing the requested glyph (the case
///                       study's environment didn't render `🤍` / `❤️`).
/// - `system`          — centered, 40% white, italic-feel small caption
///
/// The vibe color is passed in (not derived) so DS stays domain-light.
public struct BRChatBubble: View {
    public enum Side { case sent, received }

    private let kind: ChatMessage.Kind
    private let side: Side
    private let vibeColor: Color

    public init(kind: ChatMessage.Kind, side: Side, vibeColor: Color) {
        self.kind = kind
        self.side = side
        self.vibeColor = vibeColor
    }

    public var body: some View {
        switch self.kind {
        case .system(let text):
            self.systemRow(text)
        case .text(let body):
            self.textRow(body)
        case .sticker(let emoji):
            self.stickerRow(emoji)
        }
    }

    // MARK: - System

    private func systemRow(_ text: String) -> some View {
        HStack {
            Spacer(minLength: 0)
            Text(text)
                .font(.system(size: 11))
                .foregroundStyle(Color.white.opacity(0.4))
            Spacer(minLength: 0)
        }
    }

    // MARK: - Text bubble

    private func textRow(_ text: String) -> some View {
        HStack(spacing: 0) {
            if self.side == .sent { Spacer(minLength: 56) }
            Text(text)
                .font(.system(size: 14, weight: self.side == .sent ? .medium : .regular))
                .foregroundStyle(self.side == .sent ? Color.black : Color.white)
                .padding(.horizontal, 15)
                .padding(.vertical, 11)
                .background(self.bubbleBackground)
                .clipShape(self.bubbleShape)
            if self.side == .received { Spacer(minLength: 56) }
        }
    }

    private var bubbleBackground: Color {
        switch self.side {
        case .sent:     return self.vibeColor.opacity(0.92)
        case .received: return Color.brBgSurface
        }
    }

    /// Tail = 6pt at bottom-left (received) or bottom-right (sent),
    /// all other corners 20pt — matches spec §4.2.
    private var bubbleShape: some Shape {
        UnevenRoundedRectangle(
            topLeadingRadius: 20,
            bottomLeadingRadius: self.side == .sent ? 20 : 6,
            bottomTrailingRadius: self.side == .sent ? 6 : 20,
            topTrailingRadius: 20,
            style: .continuous
        )
    }

    // MARK: - Sticker

    private func stickerRow(_ payload: String) -> some View {
        HStack(spacing: 0) {
            if self.side == .sent { Spacer(minLength: 0) }
            self.stickerContent(payload)
                .padding(.vertical, 4)
            if self.side == .received { Spacer(minLength: 0) }
        }
    }

    @ViewBuilder
    private func stickerContent(_ payload: String) -> some View {
        if Self.looksLikeSFSymbol(payload) {
            Image(systemName: payload)
                .font(.system(size: 56, weight: .regular))
                .foregroundStyle(Color.brTextPrimary)
        } else {
            Text(payload)
                .font(.system(size: 60))
        }
    }

    /// A payload is treated as an SF Symbol name when its first character
    /// is an ASCII letter — emoji codepoints aren't in that range, so the
    /// detection is unambiguous.
    private static func looksLikeSFSymbol(_ payload: String) -> Bool {
        guard let first = payload.unicodeScalars.first else { return false }
        return ("a"..."z").contains(Character(first))
            || ("A"..."Z").contains(Character(first))
    }
}
