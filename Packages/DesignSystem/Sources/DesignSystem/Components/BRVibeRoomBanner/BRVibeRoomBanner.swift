import SwiftUI
import Models

/// Top banner of a Vibe Room inviting the user to send a collective vibe to
/// the group. Matches the Figma `VibeRoomBanner` set (node 228:923, 8 vibe
/// variants).
///
/// The background and border are filled with the vibe color at 12% / 25%
/// opacity. The "Envoyer" pill uses the full vibe color with black text.
/// Mélancolie's 0.7 nuance is automatically applied across all three.
public struct BRVibeRoomBanner: View {
    private let vibe: Vibe
    private let action: () -> Void

    public init(vibe: Vibe, action: @escaping () -> Void) {
        self.vibe = vibe
        self.action = action
    }

    public var body: some View {
        HStack(spacing: BRSpacing.sm) {
            BRVibeIcon(self.vibe, kind: .banner, size: 22)

            VStack(alignment: .leading, spacing: 2) {
                Text(self.vibe.bannerTitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.brTextPrimary)
                    .lineLimit(1)
                Text("An emoji everyone receives")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.6))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            self.sendButton
        }
        .padding(.horizontal, BRSpacing.sm)
        .padding(.vertical, BRSpacing.sm)
        .background(
            RoundedRectangle(cornerRadius: BRRadius.md, style: .continuous)
                .fill(self.vibe.color.opacity(0.12 * self.vibe.swatchOpacity))
        )
        .overlay(
            RoundedRectangle(cornerRadius: BRRadius.md, style: .continuous)
                .strokeBorder(self.vibe.color.opacity(0.25 * self.vibe.swatchOpacity), lineWidth: 1)
        )
    }

    private var sendButton: some View {
        Button(action: self.action) {
            Text("Send")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.brTextInverse)
                .padding(.horizontal, BRRadius.md)
                .padding(.vertical, 7)
                .background(
                    Capsule(style: .continuous)
                        .fill(self.vibe.color.opacity(self.vibe.swatchOpacity))
                )
                .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
