import Foundation
import API

/// Top-level dependency container. Plain struct passed top-down from the
/// `AppCoordinator` so any layer (Coordinator → ViewModel) can inject the
/// services it needs without singletons.
///
/// Each backend resource has its own service. `MyFeedService` (mine) is
/// separate from `PostService` (friends' feed) so their caches, auth scopes,
/// and write semantics stay decoupled.
@MainActor
struct ServiceContainer {
    let postService: PostService
    let myFeedService: MyFeedService
    let vibeRoomsService: VibeRoomsService
    let chatService: ChatService
    let careModeService: CareModeService

    static let live: ServiceContainer = .init(
        postService: MockPostService(),
        myFeedService: MockMyFeedService(),
        vibeRoomsService: MockVibeRoomsService(),
        chatService: MockChatService(),
        careModeService: MockCareModeService()
    )

    #if DEBUG
    static let preview: ServiceContainer = .init(
        postService: MockPostService(latency: .zero),
        myFeedService: MockMyFeedService(publishLatency: .zero),
        vibeRoomsService: MockVibeRoomsService(latency: .zero),
        chatService: MockChatService(latency: .zero),
        careModeService: MockCareModeService(latency: .zero)
    )
    #endif
}
