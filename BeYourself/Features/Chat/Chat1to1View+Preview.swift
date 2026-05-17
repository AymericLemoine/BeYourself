import SwiftUI
import API
import Models

#Preview("Chill / marie") {
    Chat1to1View(viewModel: Chat1to1ViewModel(
        friend: .preview(id: "user-marie", username: "marie", initial: "M", palette: .red),
        vibe: .chill,
        chatService: MockChatService(latency: .zero)
    ))
    .preferredColorScheme(.dark)
}

#Preview("Mélancolie / ana") {
    Chat1to1View(viewModel: Chat1to1ViewModel(
        friend: .preview(id: "user-ana", username: "ana", initial: "A", palette: .red),
        vibe: .melancolie,
        chatService: MockChatService(latency: .zero)
    ))
    .preferredColorScheme(.dark)
}

private extension User {
    static func preview(id: String, username: String, initial: String, palette: AvatarPalette) -> User {
        User(
            id: id,
            username: username,
            isVerified: false,
            avatar: Avatar(url: nil, initial: initial, palette: palette)
        )
    }
}
