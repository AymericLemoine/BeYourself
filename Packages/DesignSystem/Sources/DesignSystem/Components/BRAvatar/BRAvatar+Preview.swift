import SwiftUI

#Preview("Photo") {
    HStack(spacing: BRSpacing.md) {
        BRAvatar(
            photoURL: URL(string: "https://picsum.photos/seed/anyme-avatar/72/72"),
            fallback: .init(initial: "A", color: .brBrandAvatarGreen),
            size: .feedHeader
        )
        BRAvatar(
            photoURL: URL(string: "https://picsum.photos/seed/marie-realmoji/48/48"),
            fallback: .init(initial: "M", color: .brAvatarPaletteRed),
            size: .realmoji,
            ringColor: .brBgPrimary,
            ringWidth: 1.5
        )
    }
    .padding(BRSpacing.lg)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Initial fallback") {
    BRAvatar(
        fallback: .init(initial: "T", color: .brAvatarPaletteBlue),
        size: .feedHeader
    )
    .padding(BRSpacing.lg)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
