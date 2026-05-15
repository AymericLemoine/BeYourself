import Foundation

#if DEBUG
public extension Avatar {
    static func fixture(
        url: URL? = URL(string: "https://picsum.photos/seed/anyme-avatar/72/72"),
        initial: String = "A",
        palette: AvatarPalette = .userGreen
    ) -> Avatar {
        Avatar(url: url, initial: initial, palette: palette)
    }

    static let fixtureInitialOnly = Avatar(
        url: nil,
        initial: "T",
        palette: .blue
    )
}

public extension User {
    static func fixture(
        id: String = "user-anyme",
        username: String = "anyme",
        displayName: String = "Aymeric",
        isVerified: Bool = true,
        avatar: Avatar = .fixture()
    ) -> User {
        User(
            id: id,
            username: username,
            displayName: displayName,
            isVerified: isVerified,
            avatar: avatar
        )
    }
}
#endif
