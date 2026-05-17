import SwiftUI
import Models

#Preview("Chill") {
    VibeRoomView(viewModel: VibeRoomViewModel(room: .previewChill))
        .preferredColorScheme(.dark)
}

#Preview("Mélancolie") {
    VibeRoomView(viewModel: VibeRoomViewModel(room: .previewMelancolie))
        .preferredColorScheme(.dark)
}

private extension VibeRoom {
    static var previewChill: VibeRoom {
        VibeRoom(vibe: .chill, beyourselfs: [
            .preview(id: "1", username: "marie", initial: "M", palette: .red,    seed: "marie"),
            .preview(id: "2", username: "thomas", initial: "T", palette: .blue,  seed: "thomas"),
            .preview(id: "3", username: "lena", initial: "L", palette: .orange,  seed: "lena"),
            .preview(id: "4", username: "samir", initial: "S", palette: .green,  seed: "samir")
        ])
    }

    static var previewMelancolie: VibeRoom {
        VibeRoom(vibe: .melancolie, beyourselfs: [
            .preview(id: "5", username: "ana", initial: "A", palette: .red,     seed: "ana"),
            .preview(id: "6", username: "kai", initial: "K", palette: .orange,  seed: "kai"),
            .preview(id: "7", username: "noa", initial: "N", palette: .purple,  seed: "noa")
        ])
    }
}

private extension FriendBeYourself {
    static func preview(
        id: String,
        username: String,
        initial: String,
        palette: AvatarPalette,
        seed: String
    ) -> FriendBeYourself {
        FriendBeYourself(
            id: id,
            user: User(
                id: "user-\(username)",
                username: username,
                isVerified: false,
                avatar: Avatar(url: nil, initial: initial, palette: palette)
            ),
            vibeId: "chill",
            postedAt: .now,
            photoUrl: URL(string: "https://picsum.photos/seed/\(seed)-photo/600/800")!,
            pipUrl:   URL(string: "https://picsum.photos/seed/\(seed)-pip/200/280")!
        )
    }
}
