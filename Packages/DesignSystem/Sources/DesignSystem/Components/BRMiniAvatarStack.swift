import SwiftUI

/// Horizontal stack of overlapping 22pt avatars (BeReal Vibe Pulse pattern).
///
/// - Shows up to 3 avatars, ringed in `ringColor` (typically the parent's
///   background so the rings cut clean overlap notches).
/// - If `totalCount` exceeds the visible avatars, a `+N` counter is appended
///   on `brBgSurfaceElevated`.
///
/// ```swift
/// BRMiniAvatarStack(
///     avatars: [
///         .init(initial: "M", color: .brAvatarPaletteRed),
///         .init(initial: "T", color: .brAvatarPaletteBlue),
///         .init(initial: "L", color: .brAvatarPaletteOrange),
///     ],
///     totalCount: 5,
///     ringColor: .brBgSurface
/// )
/// ```
public struct BRMiniAvatarStack: View {
    public static let defaultMaxVisible: Int = 3

    private let avatars: [BRAvatarInitial]
    private let totalCount: Int
    private let ringColor: Color
    private let maxVisible: Int

    public init(
        avatars: [BRAvatarInitial],
        totalCount: Int? = nil,
        ringColor: Color = .brBgSurface,
        maxVisible: Int = BRMiniAvatarStack.defaultMaxVisible
    ) {
        self.avatars = avatars
        self.totalCount = totalCount ?? avatars.count
        self.ringColor = ringColor
        self.maxVisible = maxVisible
    }

    public var body: some View {
        let visible = Array(self.avatars.prefix(self.maxVisible))
        let overflow = max(0, self.totalCount - visible.count)

        HStack(spacing: -6) {
            ForEach(Array(visible.enumerated()), id: \.offset) { _, avatar in
                self.avatarView(avatar)
            }
            if overflow > 0 {
                self.counterView(overflow)
            }
        }
    }

    private func avatarView(_ a: BRAvatarInitial) -> some View {
        ZStack {
            Circle().fill(a.color)
            Text(a.initial)
                .font(.system(size: 10, weight: .medium))
                .foregroundStyle(Color.brTextPrimary)
        }
        .frame(width: 22, height: 22)
        .overlay(Circle().strokeBorder(self.ringColor, lineWidth: 2))
    }

    private func counterView(_ n: Int) -> some View {
        ZStack {
            Circle().fill(Color.brBgSurfaceElevated)
            Text("+\(n)")
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(Color.brTextSecondary)
        }
        .frame(width: 22, height: 22)
        .overlay(Circle().strokeBorder(self.ringColor, lineWidth: 2))
    }
}
