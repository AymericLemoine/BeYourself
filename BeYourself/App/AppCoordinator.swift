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
    @Published var fullScreen: FullScreen?

    enum Sheet: Identifiable {
        case postDetail(Post)
        var id: String {
            switch self {
            case .postDetail(let p): return "post-\(p.id)"
            }
        }
    }

    /// Push destinations carried in the `NavigationPath`. Hashable so
    /// `NavigationStack` can manage them.
    enum Route: Hashable {
        case vibeRoom(VibeRoom)
        case chat1to1(friend: User, vibe: Vibe)
        /// Group chat for an entire Vibe Room. Reuses the 1:1 chat surface
        /// with a synthetic "group" friend so the page renders the same
        /// chrome (halo, header, input bar) — the user is just talking to
        /// the room instead of a single person.
        case groupChat(vibe: Vibe)
    }

    enum FullScreen: Identifiable {
        case publish
        var id: String {
            switch self {
            case .publish: return "publish"
            }
        }
    }

    private let services: ServiceContainer

    /// FeedViewModel is created lazily and **kept alive** by the coordinator
    /// so its `state` survives parent re-renders (e.g. fullScreenCover open /
    /// close, sheet open / close). If we created a fresh VM in `makeFeed()`
    /// every call, `@ObservedObject` would re-subscribe to a new `.idle`
    /// instance every render and the loaded feed would disappear.
    private lazy var feedViewModel: FeedViewModel = FeedViewModel(
        postService: self.services.postService,
        myFeedService: self.services.myFeedService,
        vibeRoomsService: self.services.vibeRoomsService,
        careModeService: self.services.careModeService,
        onOpenPost: { [weak self] post in
            self?.sheet = .postDetail(post)
        },
        onTapPublishCTA: { [weak self] in
            self?.openCamera()
        },
        onOpenRoom: { [weak self] room in
            self?.path.append(Route.vibeRoom(room))
        },
        onOpenCareModeChat: { [weak self] friend in
            // Care Mode banner taps land on the 1:1 chat — the implied
            // vibe context is always Mélancolie (the friend is in pattern).
            self?.path.append(Route.chat1to1(friend: friend, vibe: .melancolie))
        }
    )

    init(services: ServiceContainer) {
        self.services = services
    }

    // MARK: - Root
    @ViewBuilder
    func makeRoot() -> some View {
        NavigationStack(
            path: Binding(get: { self.path }, set: { self.path = $0 })
        ) {
            RootTabView(
                feed: { self.makeFeed() },
                onCameraTap: { [weak self] in self?.openCamera() }
            )
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .vibeRoom(let room):
                    self.makeVibeRoom(room)
                case .chat1to1(let friend, let vibe):
                    self.makeChat(friend: friend, vibe: vibe)
                case .groupChat(let vibe):
                    self.makeGroupChat(vibe: vibe)
                }
            }
            .sheet(
                item: Binding(get: { self.sheet }, set: { self.sheet = $0 })
            ) { sheet in
                switch sheet {
                case .postDetail(let post):
                    self.makePostDetailPlaceholder(post)
                }
            }
            .fullScreenCover(
                item: Binding(get: { self.fullScreen }, set: { self.fullScreen = $0 })
            ) { screen in
                switch screen {
                case .publish:
                    self.makePublish()
                }
            }
        }
    }

    // MARK: - Feed
    private func makeFeed() -> some View {
        // Always returns the same FeedViewModel — see `feedViewModel` above
        // for the why. State survives re-renders this way.
        FeedView(viewModel: self.feedViewModel)
    }

    private func openCamera() {
        self.fullScreen = .publish
    }

    // MARK: - Publish
    private func makePublish() -> some View {
        // The vibe-picker sheet is presented locally by PublishView — the
        // coordinator only handles "close" + "send-completed" navigation.
        let vm = PublishViewModel(
            myFeedService: self.services.myFeedService,
            onClose: { [weak self] in
                self?.fullScreen = nil
            },
            onSend: { [weak self] _ in
                // Publish succeeded — dismiss back to the feed. The feed
                // will pick up the new post automatically via its
                // MyFeedService subscription.
                self?.fullScreen = nil
            }
        )
        return PublishView(viewModel: vm)
    }

    // MARK: - Vibe Room

    private func makeVibeRoom(_ room: VibeRoom) -> some View {
        let vm = VibeRoomViewModel(
            room: room,
            onClose: { [weak self] in
                guard let self else { return }
                guard !self.path.isEmpty else { return }
                self.path.removeLast()
            },
            onOpenGroupChat: { [weak self] room in
                self?.path.append(Route.groupChat(vibe: room.vibe))
            },
            onOpenDM: { [weak self] user, room in
                self?.path.append(Route.chat1to1(friend: user, vibe: room.vibe))
            }
        )
        return VibeRoomView(viewModel: vm)
    }

    // MARK: - Chat 1:1

    private func makeChat(friend: User, vibe: Vibe) -> some View {
        let vm = Chat1to1ViewModel(
            friend: friend,
            vibe: vibe,
            chatService: self.services.chatService,
            onClose: { [weak self] in
                guard let self, !self.path.isEmpty else { return }
                self.path.removeLast()
            }
        )
        return Chat1to1View(viewModel: vm)
    }

    // MARK: - Group chat
    //
    // Reuses Chat1to1View with a synthetic "group" User whose id is
    // `group-<vibe>`. MockChatService has no scripted thread for that id,
    // so the chat opens empty — the user is starting the conversation.

    private func makeGroupChat(vibe: Vibe) -> some View {
        let groupFriend = User(
            id: "group-\(vibe.rawValue)",
            username: "\(vibe.displayName) group",
            isVerified: false,
            avatar: Avatar(
                url: nil,
                initial: String(vibe.displayName.prefix(1)),
                palette: .userGreen
            )
        )
        let vm = Chat1to1ViewModel(
            friend: groupFriend,
            vibe: vibe,
            chatService: self.services.chatService,
            isGroup: true,
            onClose: { [weak self] in
                guard let self, !self.path.isEmpty else { return }
                self.path.removeLast()
            }
        )
        return Chat1to1View(viewModel: vm)
    }

    // MARK: - Placeholder for a post-detail sheet
    private func makePostDetailPlaceholder(_ post: Post) -> some View {
        Text("Post: \(post.user.username)")
            .preferredColorScheme(.dark)
    }
}
