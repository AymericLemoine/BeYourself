import SwiftUI

/// Vertical stack of per-post actions overlaid on the right side of a
/// `BRPostFeed` photo. Matches the Figma `Side Actions` component
/// (node 99:142 in the design system frame).
///
/// Layout (top → bottom, 16pt gap):
/// - **Send** — `paperplane.fill` 22pt white
/// - **Comment** — `text.bubble.fill` 22pt white, with an optional pill badge
///   (e.g. `"9+"`) on its trailing edge
/// - **RealMoji** — 40pt white circle with a black smile icon
public struct BRSideActionsStack: View {
    private let commentBadge: String?
    private let onSend: () -> Void
    private let onComment: () -> Void
    private let onRealmoji: () -> Void

    public init(
        commentBadge: String? = nil,
        onSend: @escaping () -> Void = {},
        onComment: @escaping () -> Void = {},
        onRealmoji: @escaping () -> Void = {}
    ) {
        self.commentBadge = commentBadge
        self.onSend = onSend
        self.onComment = onComment
        self.onRealmoji = onRealmoji
    }

    public var body: some View {
        VStack(spacing: BRSpacing.md) {
            self.sendButton
            self.commentButton
            self.realmojiButton
        }
    }

    private var sendButton: some View {
        Button(action: self.onSend) {
            Image(systemName: "paperplane.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var commentButton: some View {
        Button(action: self.onComment) {
            HStack(spacing: 4) {
                Image(systemName: "text.bubble.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.brTextPrimary)
                if let badge = self.commentBadge {
                    Text(badge)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.brTextPrimary)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule(style: .continuous)
                                .fill(Color.brBgSurfaceElevated)
                        )
                }
            }
            .frame(height: 32)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var realmojiButton: some View {
        Button(action: self.onRealmoji) {
            Image(systemName: "face.smiling.inverse")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color.brTextInverse)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color.brTextPrimary))
        }
        .buttonStyle(.plain)
    }
}
