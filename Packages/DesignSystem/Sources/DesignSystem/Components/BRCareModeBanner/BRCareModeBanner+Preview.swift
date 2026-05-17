import SwiftUI
import Models

private extension FriendInCarePattern {
    static func preview(_ username: String, initial: String, palette: AvatarPalette, days: Int) -> FriendInCarePattern {
        FriendInCarePattern(
            user: User(
                id: "user-\(username)",
                username: username,
                isVerified: false,
                avatar: Avatar(url: nil, initial: initial, palette: palette)
            ),
            daysInPattern: days
        )
    }
}

#Preview("Single friend") {
    BRCareModeBanner(
        variant: .single(.preview("marie", initial: "M", palette: .red, days: 3))
    ) {}
    .padding()
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Multiple friends") {
    BRCareModeBanner(
        variant: .multi([
            .preview("ana", initial: "A", palette: .red,    days: 3),
            .preview("noa", initial: "N", palette: .purple, days: 2)
        ])
    ) {}
    .padding()
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
