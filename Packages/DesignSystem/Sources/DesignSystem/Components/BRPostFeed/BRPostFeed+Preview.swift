import SwiftUI
import Models

private let demoAvatarFallback = BRAvatarInitial(initial: "A", color: .brBrandAvatarGreen)
private let demoAvatarPhotoURL = URL(string: "https://picsum.photos/seed/anyme-avatar/72/72")
private let demoRealmojiURLs: [URL] = [
    URL(string: "https://picsum.photos/seed/marie-realmoji/48/48")!,
    URL(string: "https://picsum.photos/seed/thomas-realmoji/48/48")!,
    URL(string: "https://picsum.photos/seed/lena-realmoji/48/48")!,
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
            avatarPhotoURL: demoAvatarPhotoURL,
            avatarFallback: demoAvatarFallback,
            username: "anyme",
            isVerified: true,
            timestamp: "Il y a 8 h",
            state: .default,
            realmojiAvatarURLs: demoRealmojiURLs,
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
            avatarPhotoURL: demoAvatarPhotoURL,
            avatarFallback: demoAvatarFallback,
            username: "anyme",
            isVerified: true,
            timestamp: "Il y a 8 h",
            state: .withVibe(.chill),
            realmojiAvatarURLs: demoRealmojiURLs,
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
            avatarPhotoURL: demoAvatarPhotoURL,
            avatarFallback: demoAvatarFallback,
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
