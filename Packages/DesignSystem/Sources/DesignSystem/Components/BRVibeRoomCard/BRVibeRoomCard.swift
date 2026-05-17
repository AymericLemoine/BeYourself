import SwiftUI
import Models

/// Compact card shown in the home-feed Vibe Pulse carousel — one per active
/// Room. Matches the Figma `VibeRoomCard` set (node 190:502, 8 variants).
///
/// Layout: 3pt vibe-colored left border + emoji 22pt + subtitle 11pt + a
/// mini avatar stack at the bottom. The whole card is a single `Button`.
public struct BRVibeRoomCard: View {
    private let vibe: Vibe
    private let avatars: [BRAvatarInitial]
    private let totalFriends: Int
    private let action: () -> Void

    public init(
        vibe: Vibe,
        avatars: [BRAvatarInitial],
        totalFriends: Int? = nil,
        action: @escaping () -> Void
    ) {
        self.vibe = vibe
        self.avatars = avatars
        self.totalFriends = totalFriends ?? avatars.count
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            HStack(spacing: 0) {
                Rectangle()
                    .fill(self.vibe.color.opacity(self.vibe.swatchOpacity))
                    .frame(width: 3)

                VStack(alignment: .leading, spacing: BRSpacing.xxs) {
                    BRVibeIcon(self.vibe, size: 22)

                    Text(self.vibe.subtitle)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(Color.brTextSecondary)
                        .lineLimit(1)

                    Spacer(minLength: 0)

                    BRMiniAvatarStack(
                        avatars: self.avatars,
                        totalCount: self.totalFriends,
                        ringColor: .brBgSurface
                    )
                }
                .padding(.horizontal, BRSpacing.sm)
                .padding(.vertical, BRSpacing.sm)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(width: 175)
            .background(Color.brBgSurface)
            .clipShape(RoundedRectangle(cornerRadius: BRRadius.md,
                                        style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: BRRadius.md,
                                           style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
