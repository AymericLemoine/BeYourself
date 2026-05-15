import SwiftUI
import Combine
import Models

/// Root coordinator — owns the navigation path + sheets, builds ViewModels
/// with their dependencies, and decides what to show next. The Views never
/// reach into navigation state directly; they call closures the coordinator
/// installed on the ViewModel at construction time.
@MainActor
final class AppCoordinator: ObservableObject {

    @Published var path = NavigationPath()
    @Published var sheet: Sheet?

    enum Sheet: Identifiable {
        case postDetail(Post)
        var id: String {
            switch self {
            case .postDetail(let p): return "post-\(p.id)"
            }
        }
    }

    private let services: ServiceContainer

    init(services: ServiceContainer) {
        self.services = services
    }

    // MARK: - Root
    @ViewBuilder
    func makeRoot() -> some View {
        NavigationStack(
            path: Binding(get: { self.path }, set: { self.path = $0 })
        ) {
            self.makeFeed()
                .sheet(
                    item: Binding(get: { self.sheet }, set: { self.sheet = $0 })
                ) { sheet in
                    switch sheet {
                    case .postDetail(let post):
                        self.makePostDetailPlaceholder(post)
                    }
                }
        }
    }

    // MARK: - Feed
    private func makeFeed() -> some View {
        let vm = FeedViewModel(
            postService: self.services.postService,
            onOpenPost: { [weak self] post in
                self?.sheet = .postDetail(post)
            },
            onTapPublishCTA: { [weak self] in
                self?.openCamera()
            }
        )
        return FeedView(viewModel: vm)
    }

    private func openCamera() {
        // V1 stub — wire up the capture flow later.
    }

    // MARK: - Placeholder for a post-detail sheet
    private func makePostDetailPlaceholder(_ post: Post) -> some View {
        Text("Post: \(post.user.username)")
            .preferredColorScheme(.dark)
    }
}
