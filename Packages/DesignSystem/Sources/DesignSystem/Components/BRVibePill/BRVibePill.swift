import SwiftUI
import Models

/// Vibe entry chip used on the publication screen — matches the Figma
/// `VibePill` set (node 178:498, 9 variants = empty + 8 vibes).
///
/// API:
/// - `vibe: nil` → empty state: tri-color gradient disc + label "Vibe"
/// - `vibe: .chill` → selected state: vibe icon + vibe display name
///
/// On selected variants, the pill's border picks up the vibe color at 60%
/// opacity (already includes the Mélancolie 0.7 nuance).
public struct BRVibePill: View {
    private let vibe: Vibe?
    private let action: () -> Void

    public init(vibe: Vibe?, action: @escaping () -> Void) {
        self.vibe = vibe
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            HStack(spacing: BRSpacing.xs) {
                if let vibe = self.vibe {
                    BRVibeIcon(vibe, size: 14)
                    Text(vibe.displayName)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.brTextPrimary)
                } else {
                    self.gradientDisc
                    Text("Vibe")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.brTextPrimary)
                }
            }
            .padding(.horizontal, BRSpacing.sm)
            .frame(height: 36)
            .background(
                Capsule(style: .continuous)
                    .fill(Color.brBgSurface.opacity(0.85))
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(self.borderColor, lineWidth: 1)
            )
            .contentShape(Capsule(style: .continuous))
        }
        .buttonStyle(.plain)
    }

    /// 12pt tri-color gradient disc used in the empty state.
    private var gradientDisc: some View {
        Circle()
            .fill(
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color(hex: 0x5DCAA5), location: 0.0),
                        .init(color: Color(hex: 0xAFA9EC), location: 0.5),
                        .init(color: Color(hex: 0xF0997B), location: 1.0),
                    ]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: 12, height: 12)
    }

    private var borderColor: Color {
        guard let vibe = self.vibe else { return Color.white.opacity(0.18) }
        return vibe.color.opacity(0.6 * vibe.swatchOpacity)
    }
}
