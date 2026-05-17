import Foundation
import DesignSystem
import Models

/// Presentation model for a single row in the home feed.
///
/// All derived display data (avatar fallback bridge, formatted timestamp,
/// `BRPostFeedState`, comment-badge string, …) is computed once in the
/// ViewModel and packaged here. The View becomes a pure function of the
/// rows — no per-render derivation.
struct PostRowDisplayViewModel: Identifiable, Sendable {
    let id: String
    let post: Post

    // Header
    let avatarPhotoURL: URL?
    let avatarFallback: BRAvatarInitial
    let username: String
    let isVerified: Bool
    let timestamp: String

    // Photo + state
    let photoURL: URL
    let pipURL: URL
    let state: BRPostFeedState

    // Overlays
    let realmojiAvatarURLs: [URL]
    let realmojiCount: Int
    let commentsCount: Int
    let comments: [BRPostComment]

    // Side actions
    let sideActionsCommentBadge: String?
}
