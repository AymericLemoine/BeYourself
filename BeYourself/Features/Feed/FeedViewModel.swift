import Foundation
import Combine
import API
import DesignSystem
import Models

/// Home-feed ViewModel.
///
/// Exposes a single `State` the View renders by switching on it. The `.loaded`
/// case carries a list of `PostRowDisplayViewModel` values — *fully derived presentation
/// data*. The View never reaches back into `Post` to compute timestamps,
/// `BRPostFeedState`, comment-badge strings, etc.
///
/// Navigation is delegated to closures (Coordinator pattern) so the ViewModel
/// never imports SwiftUI / `NavigationPath`.
@MainActor
final class FeedViewModel: ObservableObject {

    enum State: Equatable {
        case idle
        case loading
        case loaded(rows: [PostRowDisplayViewModel])
        case empty
        case error(String)
        
        static func == (lhs: FeedViewModel.State, rhs: FeedViewModel.State) -> Bool {
            switch (lhs, rhs) {
            case (.idle, .idle):
                return true
                
            case (.loading, .loading):
                return true
                
            case (.loaded, .loaded):
                return true
                
            case (.empty, .empty):
                return true
            
            case (.error, .error):
                return true
                
            default:
                return false
            }
        }
    }

    @Published private(set) var state: State = .idle

    private let postService: PostService
    private let onOpenPost: (Post) -> Void
    private let onTapPublishCTA: () -> Void

    init(
        postService: PostService,
        onOpenPost: @escaping (Post) -> Void = { _ in },
        onTapPublishCTA: @escaping () -> Void = {}
    ) {
        self.postService = postService
        self.onOpenPost = onOpenPost
        self.onTapPublishCTA = onTapPublishCTA
    }

    // MARK: - Loading

    func load() async {
        guard self.state != .loading else { return }
        self.state = .loading
        do {
            let posts = try await self.postService.fetchFeed()
            if posts.isEmpty {
                self.state = .empty
            } else {
                let rows = posts.map(self.makeRow(from:))
                self.state = .loaded(rows: rows)
            }
        } catch {
            self.state = .error(error.localizedDescription)
        }
    }

    func refresh() async { await self.load() }

    // MARK: - Per-row actions

    func openPost(_ row: PostRowDisplayViewModel) {
        self.onOpenPost(row.post)
    }

    func tapSend(_ row: PostRowDisplayViewModel) {
        // V1 stub — wire share flow later.
    }

    func tapComment(_ row: PostRowDisplayViewModel) {
        self.onOpenPost(row.post)
    }

    func tapRealmoji(_ row: PostRowDisplayViewModel) {
        // V1 stub — wire realmoji picker later.
    }

    func tapPublishCTA() {
        self.onTapPublishCTA()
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
            timestamp: post.postedAt.relativeFR(),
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
