import SwiftUI
import Models

/// Horizontal stack of overlapping 22pt avatars (BeYourself Vibe Pulse pattern).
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

    private let photoURLs: [URL?]
    private let fallbacks: [BRAvatarInitial]
    private let totalCount: Int
    private let ringColor: Color
    private let maxVisible: Int

    public init(
        avatars: [BRAvatarInitial],
        totalCount: Int? = nil,
        ringColor: Color = .brBgSurface,
        maxVisible: Int = BRMiniAvatarStack.defaultMaxVisible
    ) {
        self.photoURLs = avatars.map { _ in nil }
        self.fallbacks = avatars
        self.totalCount = totalCount ?? avatars.count
        self.ringColor = ringColor
        self.maxVisible = maxVisible
    }

    public init(
        photoURLs: [URL?],
        fallbacks: [BRAvatarInitial],
        totalCount: Int? = nil,
        ringColor: Color = .brBgSurface,
        maxVisible: Int = BRMiniAvatarStack.defaultMaxVisible
    ) {
        self.photoURLs = photoURLs
        self.fallbacks = fallbacks
        self.totalCount = totalCount ?? fallbacks.count
        self.ringColor = ringColor
        self.maxVisible = maxVisible
    }

    public var body: some View {
        let count = min(self.photoURLs.count, self.fallbacks.count)
        let indices = Array(0..<count).prefix(self.maxVisible)
        let overflow = max(0, self.totalCount - indices.count)

        HStack(spacing: -6) {
            ForEach(Array(indices.enumerated()), id: \.offset) { _, index in
                BRAvatar(
                    photoURL: self.photoURLs[index],
                    fallback: self.fallbacks[index],
                    size: .mini,
                    ringColor: self.ringColor,
                    ringWidth: 2
                )
            }
            if overflow > 0 {
                self.counterView(overflow)
            }
        }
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
