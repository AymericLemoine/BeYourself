import SwiftUI
import Models

/// Input bar at the bottom of the 1:1 chat (spec §4.6).
///
/// Four slots:
/// 1. Camera button (SF Symbol `camera.fill`, opens the camera in V2)
/// 2. Sticker toggle — vibe emoji + when `isStickerActive == true` flips to
///    the active style (vibe-tinted background + 1.5pt vibe border)
/// 3. Text input pill — placeholder switches off when the user types
/// 4. Microphone OR send button — when `text` is non-empty the right slot
///    swaps to a vibe-colored send (per spec, "le bouton se transforme en
///    bouton Envoyer couleur vibe")
public struct BRChatInputBar: View {
    @Binding private var text: String
    private let vibe: Vibe
    private let isStickerActive: Bool
    private let onCamera: () -> Void
    private let onToggleStickers: () -> Void
    private let onMicHold: () -> Void
    private let onSend: () -> Void

    public init(
        text: Binding<String>,
        vibe: Vibe,
        isStickerActive: Bool = false,
        onCamera: @escaping () -> Void,
        onToggleStickers: @escaping () -> Void,
        onMicHold: @escaping () -> Void,
        onSend: @escaping () -> Void
    ) {
        self._text = text
        self.vibe = vibe
        self.isStickerActive = isStickerActive
        self.onCamera = onCamera
        self.onToggleStickers = onToggleStickers
        self.onMicHold = onMicHold
        self.onSend = onSend
    }

    private var hasDraft: Bool {
        !self.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public var body: some View {
        HStack(spacing: 8) {
            self.cameraButton
            self.stickerToggle
            self.textInput
            if self.hasDraft {
                self.sendButton
            } else {
                self.micButton
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 12)
        .padding(.bottom, 18)
        .background(
            Color.black.opacity(0.95).background(.ultraThinMaterial)
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.06))
                .frame(height: 0.5)
        }
    }

    // MARK: - Buttons

    private var cameraButton: some View {
        Button(action: self.onCamera) {
            Image(systemName: "camera.fill")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Color.brTextPrimary)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Color.brBgSurface))
        }
        .buttonStyle(.plain)
    }

    private var stickerToggle: some View {
        Button(action: self.onToggleStickers) {
            Image(systemName: self.vibe.systemSymbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(self.vibe.color.opacity(self.vibe.swatchOpacity))
                .frame(width: 38, height: 38)
                .background(
                    Circle().fill(
                        self.isStickerActive
                            ? self.vibe.color.opacity(0.25 * self.vibe.swatchOpacity)
                            : Color.brBgSurface
                    )
                )
                .overlay(
                    Circle().strokeBorder(
                        self.isStickerActive
                            ? self.vibe.color.opacity(self.vibe.swatchOpacity)
                            : Color.clear,
                        lineWidth: 1.5
                    )
                )
        }
        .buttonStyle(.plain)
    }

    private var textInput: some View {
        TextField("", text: self.$text, prompt:
            Text("Ephemeral message…").foregroundStyle(Color.white.opacity(0.45))
        )
        .font(.system(size: 14))
        .foregroundStyle(Color.brTextPrimary)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(
            Capsule(style: .continuous).fill(Color.brBgSurface)
        )
        .frame(maxWidth: .infinity)
        .submitLabel(.send)
        .onSubmit { if self.hasDraft { self.onSend() } }
    }

    private var micButton: some View {
        Button(action: {}) {
            Image(systemName: "mic.fill")
                .font(.system(size: 17, weight: .regular))
                .foregroundStyle(Color.brTextPrimary)
                .frame(width: 38, height: 38)
                .background(Circle().fill(Color.brBgSurface))
        }
        .buttonStyle(.plain)
        .simultaneousGesture(LongPressGesture(minimumDuration: 0.2).onEnded { _ in self.onMicHold() })
    }

    private var sendButton: some View {
        Button(action: self.onSend) {
            Image(systemName: "arrow.up")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.brTextInverse)
                .frame(width: 38, height: 38)
                .background(
                    Circle().fill(self.vibe.color.opacity(self.vibe.swatchOpacity))
                )
        }
        .buttonStyle(.plain)
    }
}
