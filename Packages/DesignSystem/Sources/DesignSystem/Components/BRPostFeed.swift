import SwiftUI

/// Feed post — matches the Figma `Post BeReal` set (node 102:135).
///
/// Composes 3 layers around the atomic `BRPostPhoto`:
/// 1. **Header** — avatar + username + verified badge + timestamp + menu
/// 2. **`BRPostPhoto`** with caller-driven overlays:
///    - `BRVibePill` top-right (when `state == .withVibe`)
///    - RealMojis bottom-left (when `state.showsRealmojis`)
/// 3. **Comments footer** — "Voir les N commentaires" + last 2 comments
///
/// States via `BRPostFeedState`:
/// - `.default` — full layout
/// - `.withVibe(.chill)` — adds the vibe pill top-right of the photo
/// - `.clean` — header + photo + PIP only (no overlays, no footer)
public struct BRPostFeed<Photo: View, PIP: View>: View {

    // Header
    private let avatar: BRAvatarInitial
    private let username: String
    private let isVerified: Bool
    private let timestamp: String

    // State + content
    private let state: BRPostFeedState
    private let realmojiAvatars: [BRAvatarInitial]
    private let realmojiCount: Int
    private let commentsCount: Int
    private let comments: [BRPostComment]

    // Photo & PIP slots
    private let photo: () -> Photo
    private let pip: () -> PIP

    public init(
        avatar: BRAvatarInitial,
        username: String,
        isVerified: Bool = false,
        timestamp: String,
        state: BRPostFeedState = .default,
        realmojiAvatars: [BRAvatarInitial] = [],
        realmojiCount: Int = 0,
        commentsCount: Int = 0,
        comments: [BRPostComment] = [],
        @ViewBuilder photo: @escaping () -> Photo,
        @ViewBuilder pip: @escaping () -> PIP
    ) {
        self.avatar = avatar
        self.username = username
        self.isVerified = isVerified
        self.timestamp = timestamp
        self.state = state
        self.realmojiAvatars = realmojiAvatars
        self.realmojiCount = realmojiCount
        self.commentsCount = commentsCount
        self.comments = comments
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
                .overlay(alignment: .bottomLeading) {
                    if self.state.showsRealmojis,
                       !self.realmojiAvatars.isEmpty || self.realmojiCount > 0 {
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
        HStack(spacing: 12) {
            self.avatarView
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

    private var avatarView: some View {
        ZStack {
            Circle().fill(self.avatar.color)
            Text(self.avatar.initial)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
        }
        .frame(width: 36, height: 36)
    }

    // MARK: - RealMojis bar (bottom-left overlay on the photo)
    private var realmojisBar: some View {
        HStack(spacing: 8) {
            HStack(spacing: -8) {
                ForEach(Array(self.realmojiAvatars.prefix(3).enumerated()), id: \.offset) { _, a in
                    ZStack {
                        Circle().fill(a.color)
                        Text(a.initial)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.brTextPrimary)
                    }
                    .frame(width: 24, height: 24)
                    .overlay(Circle().strokeBorder(Color.brBgPrimary, lineWidth: 1.5))
                }
            }
            if self.realmojiCount > 0 {
                Text(self.formatted(self.realmojiCount))
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.brTextPrimary)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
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
            .padding(.top, 4)

            ForEach(self.comments) { c in
                Text(self.commentLine(c))
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(Color.brTextPrimary)
            }
        }
    }

    private var commentsTitle: String {
        switch self.commentsCount {
        case 0: return "Aucun commentaire"
        case 1: return "Voir le commentaire"
        default: return "Voir les \(self.commentsCount) commentaires"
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
