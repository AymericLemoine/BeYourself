import SwiftUI
import Models

private let demoAvatars: [BRAvatarInitial] = [
    .init(initial: "M", color: .brAvatarPaletteRed),
    .init(initial: "T", color: .brAvatarPaletteBlue),
    .init(initial: "L", color: .brAvatarPaletteOrange),
]

#Preview("Carousel sample") {
    ScrollView(.horizontal, showsIndicators: false) {
        HStack(spacing: 10) {
            BRVibeRoomCard(vibe: .chill, avatars: demoAvatars, totalFriends: 5) {}
            BRVibeRoomCard(vibe: .hype, avatars: demoAvatars, totalFriends: 4) {}
            BRVibeRoomCard(vibe: .focus, avatars: demoAvatars, totalFriends: 3) {}
            BRVibeRoomCard(vibe: .melancolie, avatars: demoAvatars, totalFriends: 7) {}
        }
        .padding(.horizontal, 14)
    }
    .frame(maxWidth: .infinity, maxHeight: 130)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("All vibes") {
    ScrollView {
        LazyVGrid(columns: [.init(.fixed(175)), .init(.fixed(175))], spacing: 10) {
            ForEach(Vibe.allCases, id: \.self) { vibe in
                BRVibeRoomCard(vibe: vibe, avatars: demoAvatars, totalFriends: 5) {}
            }
        }
        .padding(BRSpacing.md)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
