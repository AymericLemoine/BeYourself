import Foundation
import Combine
import API
import DesignSystem
import Models

/// Home-feed ViewModel.
///
/// Exposes a single `State` the View renders by switching on it. The `.loaded`
/// case carries a list of `PostRowDisplayViewModel` values.
/// The View never reaches back into `Post` to compute
/// timestamps, `BRPostFeedState`, comment-badge strings, etc.
///
/// **Composition** — the feed list itself contains only friends' posts. The
/// `MyFeedService` subscription only powers `hasPostedToday`, which the view
/// uses to swap the "publish a BeYourself" banner for a confirmation text once
/// the user has posted.
@MainActor
final class FeedViewModel: ObservableObject {

    /// State of the view
    /// Can be `.idle`, `.loading`, `empty`, `.error` or `.loaded`
    @Published private(set) var state: State = .idle

    /// Enum of which segmented control is presented
    @Published var feedFilter: FeedFilter = .mesAmis

    /// Tell if the user has posted today.
    /// When `true`, a banner is displayed
    @Published private(set) var hasPostedToday: Bool = false

    /// Vibe Rooms today, rendered as a horizontal carousel of
    /// `BRVibeRoomCard` instances. Only populated after `load()` succeeds
    /// and only shown by the view when `hasPostedToday` is true.
    @Published private(set) var vibeRooms: [VibeRoomDisplayViewModel] = []

    /// Friends currently in "Pattern Mélancolie". Drives the Care Mode
    /// banner above the carousel (single-friend / multi-friend variants).
    /// Empty when no friend is in pattern — the banner hides itself.
    @Published private(set) var careModePatterns: [FriendInCarePattern] = []

    // MARK: - Dependencies
    private let postService: PostService
    private let myFeedService: MyFeedService
    private let vibeRoomsService: VibeRoomsService
    private let careModeService: CareModeService
    private let onOpenPost: (Post) -> Void
    private let onTapPublishCTA: () -> Void
    private let onOpenRoom: (VibeRoom) -> Void
    private let onOpenCareModeChat: (User) -> Void

    // MARK: - Source streams
    private var friendPosts: [Post] = []
    private var rooms: [VibeRoom] = []
    private var cancellables: Set<AnyCancellable> = []

    init(
        postService: PostService,
        myFeedService: MyFeedService,
        vibeRoomsService: VibeRoomsService,
        careModeService: CareModeService,
        onOpenPost: @escaping (Post) -> Void = { _ in },
        onTapPublishCTA: @escaping () -> Void = {},
        onOpenRoom: @escaping (VibeRoom) -> Void = { _ in },
        onOpenCareModeChat: @escaping (User) -> Void = { _ in }
    ) {
        self.postService = postService
        self.myFeedService = myFeedService
        self.vibeRoomsService = vibeRoomsService
        self.careModeService = careModeService
        self.onOpenPost = onOpenPost
        self.onTapPublishCTA = onTapPublishCTA
        self.onOpenRoom = onOpenRoom
        self.onOpenCareModeChat = onOpenCareModeChat
        self.bindMyFeed()
    }

    // MARK: - Loading

    func load() async {
        guard self.state != .loading else { return }
        self.state = .loading
        do {
            // Fan-out: friend posts + vibe rooms + care mode signal in parallel.
            async let postsTask = self.postService.fetchFeed()
            async let roomsTask = self.vibeRoomsService.fetchActiveRooms()
            async let careTask  = self.careModeService.fetchCareModeSignal()
            self.friendPosts    = try await postsTask
            self.rooms          = try await roomsTask
            self.vibeRooms      = self.rooms.map(VibeRoomDisplayViewModel.init(room:))
            self.careModePatterns = (try? await careTask)?.friendsInPattern ?? []
            self.recomputeState()
        } catch {
            self.state = .error(error.localizedDescription)
        }
    }

    func refresh() async { await self.load() }

    // MARK: - Per-row actions

    func openPost(_ row: PostRowDisplayViewModel) { self.onOpenPost(row.post) }
    func tapSend(_ row: PostRowDisplayViewModel)     {}  // V1 stub
    func tapComment(_ row: PostRowDisplayViewModel)  { self.onOpenPost(row.post) }
    func tapRealmoji(_ row: PostRowDisplayViewModel) {}  // V1 stub
    func tapPublishCTA() { self.onTapPublishCTA() }

    /// Tap on a Vibe Room card in the carousel.
    func openRoom(_ display: VibeRoomDisplayViewModel) {
        guard let room = self.rooms.first(where: { $0.id == display.id }) else { return }
        self.onOpenRoom(room)
    }

    /// Tap on the Care Mode banner.
    /// - Single-friend variant → opens the chat with that friend.
    /// - Multi-friend variant → opens the chat with the first friend in
    ///   pattern (V1 stub; a real impl would push the CM4 friends sheet
    ///   per `spec-care-mode.md` §5.3).
    func tapCareModeBanner() {
        guard let friend = self.careModePatterns.first?.user else { return }
        self.onOpenCareModeChat(friend)
    }

    // MARK: - My-feed subscription

    /// Subscribes to my-feed snapshots only to derive `hasPostedToday` — the
    /// feed list itself is untouched (composed exclusively from friends'
    /// posts). When the user publishes, the banner swaps for the confirmation
    /// text without any change to the rows.
    private func bindMyFeed() {
        self.myFeedService.feedPublisher
            .map { $0.hasPostedToday() }
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .assign(to: &self.$hasPostedToday)
    }

    // MARK: - State derivation

    private func recomputeState() {
        let rows = self.friendPosts.map(self.makeRow(from:))
        self.state = rows.isEmpty ? .empty : .loaded(rows: rows)
    }

    // MARK: - Derivation (Post → PostRowDisplayViewModel)

    /// Pure mapping from a raw `Post` to the row's display payload.
    func makeRow(from post: Post) -> PostRowDisplayViewModel {
        PostRowDisplayViewModel(
            id: post.id,
            post: post,
            avatarPhotoURL: post.user.avatar.url,
            avatarFallback: post.user.avatar.brFallback,
            username: post.user.username,
            isVerified: post.user.isVerified,
            timestamp: post.postedAt.relativeShort(),
            photoURL: post.photoUrl,
            pipURL: post.pipUrl,
            state: self.feedState(for: post),
            realmojiAvatarURLs: post.realmojiAvatars,
            realmojiCount: post.realmojiCount,
            commentsCount: post.commentsCount,
            comments: post.comments.map {
                BRPostComment(username: $0.username, text: $0.text)
            },
            sideActionsCommentBadge: self.commentBadge(for: post.commentsCount)
        )
    }

    /// Maps a post's `vibeId` (string from the backend) to the design system's
    /// `BRPostFeedState`. Unknown / nil → `.default`.
    func feedState(for post: Post) -> BRPostFeedState {
        guard let id = post.vibeId, let vibe = Vibe(rawValue: id) else {
            return .default
        }
        return .withVibe(vibe)
    }

    /// Pill-friendly comment count: `nil` for 0, the raw number for 1–9,
    /// `"9+"` past 9.
    func commentBadge(for count: Int) -> String? {
        switch count {
        case 0:     return nil
        case 1...9: return "\(count)"
        default:    return "9+"
        }
    }
}
