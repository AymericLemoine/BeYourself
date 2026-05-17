import SwiftUI

/// Feed post — matches the Figma `Post BeYourself` set (node 102:135).
///
/// Composes 3 layers around the atomic `BRPostPhoto`:
/// 1. **Header** — avatar + username + verified badge + timestamp + menu
/// 2. **`BRPostPhoto`** with caller-driven overlays:
///    - `BRVibePill` top-right (when `state == .withVibe`)
///    - RealMojis bottom-left (when `state.showsRealmojis`)
/// 3. **Comments footer** — "See the N commentaries" + last 2 comments
///
/// States via `BRPostFeedState`:
/// - `.default` — full layout
/// - `.withVibe(.chill)` — adds the vibe pill top-right of the photo
/// - `.clean` — header + photo + PIP only (no overlays, no footer)
public struct BRPostFeed<Photo: View, PIP: View>: View {

    // Header
    private let avatarPhotoURL: URL?
    private let avatarFallback: BRAvatarInitial
    private let username: String
    private let isVerified: Bool
    private let timestamp: String

    // State + content
    private let state: BRPostFeedState
    private let realmojiAvatarURLs: [URL]
    private let realmojiCount: Int
    private let commentsCount: Int
    private let comments: [BRPostComment]

    // Side actions (opt-in — only enabled on the feed page)
    private let showsSideActions: Bool
    private let sideActionsCommentBadge: String?
    private let onSendTap: () -> Void
    private let onCommentTap: () -> Void
    private let onRealmojiTap: () -> Void

    // Photo & PIP slots
    private let photo: () -> Photo
    private let pip: () -> PIP

    public init(
        avatarPhotoURL: URL? = nil,
        avatarFallback: BRAvatarInitial,
        username: String,
        isVerified: Bool = false,
        timestamp: String,
        state: BRPostFeedState = .default,
        realmojiAvatarURLs: [URL] = [],
        realmojiCount: Int = 0,
        commentsCount: Int = 0,
        comments: [BRPostComment] = [],
        showsSideActions: Bool = false,
        sideActionsCommentBadge: String? = nil,
        onSendTap: @escaping () -> Void = {},
        onCommentTap: @escaping () -> Void = {},
        onRealmojiTap: @escaping () -> Void = {},
        @ViewBuilder photo: @escaping () -> Photo,
        @ViewBuilder pip: @escaping () -> PIP
    ) {
        self.avatarPhotoURL = avatarPhotoURL
        self.avatarFallback = avatarFallback
        self.username = username
        self.isVerified = isVerified
        self.timestamp = timestamp
        self.state = state
        self.realmojiAvatarURLs = realmojiAvatarURLs
        self.realmojiCount = realmojiCount
        self.commentsCount = commentsCount
        self.comments = comments
        self.showsSideActions = showsSideActions
        self.sideActionsCommentBadge = sideActionsCommentBadge
        self.onSendTap = onSendTap
        self.onCommentTap = onCommentTap
        self.onRealmojiTap = onRealmojiTap
        self.photo = photo
        self.pip = pip
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            self.header
            BRPostPhoto(photo: self.photo, pip: self.pip)
                .overlay(alignment: .topTrailing) {
                    if let vibe = self.state.vibe {
                        BRVibePill(vibe: vibe) {}
                            .padding(12)
                    }
                }
                .overlay(alignment: .trailing) {
                    if self.showsSideActions {
                        BRSideActionsStack(
                            commentBadge: self.sideActionsCommentBadge,
                            onSend: self.onSendTap,
                            onComment: self.onCommentTap,
                            onRealmoji: self.onRealmojiTap
                        )
                        .padding(.trailing, 8)
                    }
                }
                .overlay(alignment: .bottomLeading) {
                    if self.state.showsRealmojis,
                       !self.realmojiAvatarURLs.isEmpty || self.realmojiCount > 0 {
                        self.realmojisBar
                            .padding(12)
                    }
                }
            if self.state.showsComments {
                self.footer
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack(spacing: BRSpacing.sm) {
            BRAvatar(
                photoURL: self.avatarPhotoURL,
                fallback: self.avatarFallback,
                size: .feedHeader
            )
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(self.username)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(Color.brTextPrimary)
                    if self.isVerified {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color.brAccentVerified)
                    }
                }
                Text(self.timestamp)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.brTextSecondary)
            }
            Spacer(minLength: 0)
            Text("···")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.brTextPrimary)
        }
    }

    // MARK: - RealMojis bar (bottom-left overlay on the photo)
    private var realmojisBar: some View {
        HStack(spacing: BRSpacing.xs) {
            HStack(spacing: -BRSpacing.xs) {
                ForEach(Array(self.realmojiAvatarURLs.prefix(3).enumerated()), id: \.offset) { _, url in
                    BRAvatar(
                        photoURL: url,
                        fallback: .init(initial: "?", color: .brBgSurfaceElevated),
                        size: .realmoji,
                        ringColor: .brBgPrimary,
                        ringWidth: 1.5
                    )
                }
            }
            if self.realmojiCount > 0 {
                Text(self.formatted(self.realmojiCount))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.brTextPrimary)
            }
        }
        .padding(.horizontal, BRSpacing.xs)
        .padding(.vertical, BRSpacing.xxs)
        .background(
            Capsule(style: .continuous)
                .fill(Color.black.opacity(0.6))
        )
    }

    private func formatted(_ n: Int) -> String {
        guard n >= 1000 else { return "\(n)+" }
        let k = Double(n) / 1000.0
        return String(format: "%.1f k+", k).replacingOccurrences(of: ".0", with: "")
    }

    // MARK: - Footer (comments preview)
    private var footer: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: "text.bubble")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color.brTextSecondary)
                Text(self.commentsTitle)
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color.brTextSecondary)
            }
            .padding(.top, BRSpacing.xxs)

            ForEach(self.comments) { c in
                Text(self.commentLine(c))
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color.brTextPrimary)
            }
        }
    }

    private var commentsTitle: String {
        switch self.commentsCount {
        case 0: 
            return "Aucun commentaire"
            
        case 1:
            return "Voir le commentaire"
            
        default:
            return "See the \(self.commentsCount) commentaries"
        }
    }

    private func commentLine(_ c: BRPostComment) -> AttributedString {
        var attr = AttributedString("\(c.username) ")
        attr.font = .system(size: 14, weight: .semibold)
        var body = AttributedString(c.text)
        body.font = .system(size: 14, weight: .regular)
        attr.append(body)
        return attr
    }
}
