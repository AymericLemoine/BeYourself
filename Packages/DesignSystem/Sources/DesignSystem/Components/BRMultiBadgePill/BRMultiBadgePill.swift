import SwiftUI

/// Glassmorphic `+N` pill sitting in the top-trailing corner of a
/// `BRVibeRoomTile` when a friend has posted multiple BeYourselfs tagged with the
/// same vibe today (BeYourself du jour + Bonus BeYourselfs).
///
/// Per spec §2.1 / §4.1:
/// - black 55% fill + ultra-thin material backdrop for the glass effect
/// - stack icon (`square.stack.fill`) + `+N` text
/// - **N is capped at 4** in the view layer ("+4" max) so a hyperactive
///   friend doesn't dominate the grid visually; the real count is still
///   visible in R3 fullscreen
public struct BRMultiBadgePill: View {
    /// Number of *additional* BeYourselfs beyond the one displayed on the card.
    /// Pass `member.additionalCount` directly — the view caps the display
    /// at 4 internally.
    private let count: Int

    public init(count: Int) {
        self.count = count
    }

    public var body: some View {
        HStack(spacing: 3) {
            Image(systemName: "square.stack.fill")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color.white)
            Text("+\(self.displayCount)")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(Color.white)
        }
        .padding(.vertical, 3)
        .padding(.horizontal, 8)
        .background(
            Capsule(style: .continuous)
                .fill(.ultraThinMaterial)
                .overlay(
                    Capsule(style: .continuous).fill(Color.black.opacity(0.55))
                )
        )
        .accessibilityLabel(Text("\(self.count + 1) BeYourselfs in this vibe"))
    }

    private var displayCount: Int { min(self.count, 4) }
}
