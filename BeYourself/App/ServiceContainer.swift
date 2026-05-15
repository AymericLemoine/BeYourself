import Foundation
import API

/// Top-level dependency container. Plain struct passed top-down from the
/// `AppCoordinator` so any layer (Coordinator → ViewModel) can inject the
/// services it needs without singletons.
struct ServiceContainer {
    let postService: PostService

    static let live: ServiceContainer = .init(
        postService: MockPostService()
    )

    #if DEBUG
    static let preview: ServiceContainer = .init(
        postService: MockPostService(latency: .zero)
    )
    #endif
}
