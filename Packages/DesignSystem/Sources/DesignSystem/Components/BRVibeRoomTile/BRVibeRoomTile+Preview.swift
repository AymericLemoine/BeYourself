import SwiftUI
import Models

#Preview("Tile — single, with unread") {
    BRVibeRoomTile(
        username: "marie",
        avatarPhotoURL: nil,
        avatarFallback: BRAvatarInitial(initial: "M", color: .brAvatarPaletteRed),
        unreadCount: 2,
        badgeColor: Vibe.chill.color,
        pageCount: 1,
        photo: { _ in Rectangle().fill(Color.purple.gradient) },
        pip:   { _ in Rectangle().fill(Color.orange.gradient) },
        action: {}
    )
    .frame(width: 170)
    .padding()
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Tile — multi (3), with unread") {
    BRVibeRoomTile(
        username: "marie",
        avatarPhotoURL: nil,
        avatarFallback: BRAvatarInitial(initial: "M", color: .brAvatarPaletteRed),
        unreadCount: 2,
        badgeColor: Vibe.chill.color,
        pageCount: 3,
        photo: { i in
            // Different gradient per page so swiping is visible.
            Rectangle().fill([Color.purple, Color.teal, Color.indigo][i % 3].gradient)
        },
        pip: { _ in Rectangle().fill(Color.orange.gradient) },
        action: {}
    )
    .frame(width: 170)
    .padding()
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Tile — multi (5 → cap 4)") {
    BRVibeRoomTile(
        username: "marie",
        avatarPhotoURL: nil,
        avatarFallback: BRAvatarInitial(initial: "M", color: .brAvatarPaletteRed),
        unreadCount: 0,
        badgeColor: Vibe.melancolie.color,
        pageCount: 5,
        photo: { _ in Rectangle().fill(Color.gray.gradient) },
        pip:   { _ in Rectangle().fill(Color.white) },
        action: {}
    )
    .frame(width: 170)
    .padding()
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
