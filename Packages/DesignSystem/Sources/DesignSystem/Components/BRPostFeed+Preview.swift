import SwiftUI

private let demoAvatar = BRAvatarInitial(initial: "A", color: .brBrandAvatarGreen)
private let demoRealmojis: [BRAvatarInitial] = [
    .init(initial: "M", color: .brAvatarPaletteRed),
    .init(initial: "T", color: .brAvatarPaletteBlue),
    .init(initial: "L", color: .brAvatarPaletteOrange),
]
private let demoComments: [BRPostComment] = [
    .init(username: "marie",    text: "trop beau ce moment 😍"),
    .init(username: "thomas_x", text: "haha la PIP"),
]

private let photoGradient = LinearGradient(
    colors: [Color(red: 0.55, green: 0.5, blue: 0.45),
             Color(red: 0.18, green: 0.16, blue: 0.14)],
    startPoint: .topLeading, endPoint: .bottomTrailing
)
private let pipGradient = LinearGradient(
    colors: [Color(red: 0.10, green: 0.10, blue: 0.10),
             Color(red: 0.30, green: 0.26, blue: 0.24)],
    startPoint: .top, endPoint: .bottom
)

#Preview("Default") {
    ScrollView {
        BRPostFeed(
            avatar: demoAvatar,
            username: "anyme",
            isVerified: true,
            timestamp: "Il y a 8 h",
            state: .default,
            realmojiAvatars: demoRealmojis,
            realmojiCount: 8549,
            commentsCount: 250,
            comments: demoComments,
            photo: { photoGradient },
            pip:   { pipGradient }
        )
        .padding(BRSpacing.md)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("With Vibe = Chill") {
    ScrollView {
        BRPostFeed(
            avatar: demoAvatar,
            username: "anyme",
            isVerified: true,
            timestamp: "Il y a 8 h",
            state: .withVibe(.chill),
            realmojiAvatars: demoRealmojis,
            realmojiCount: 8549,
            commentsCount: 250,
            comments: demoComments,
            photo: { photoGradient },
            pip:   { pipGradient }
        )
        .padding(BRSpacing.md)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Clean") {
    ScrollView {
        BRPostFeed(
            avatar: demoAvatar,
            username: "anyme",
            isVerified: true,
            timestamp: "Il y a 8 h",
            state: .clean,
            photo: { photoGradient },
            pip:   { pipGradient }
        )
        .padding(BRSpacing.md)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
