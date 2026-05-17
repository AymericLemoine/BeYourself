import SwiftUI
import Models

/// Round chat-entry button sitting in the top-trailing of a Vibe Room.
///
/// Dark surface circle with a white chat-bubble icon. The unread-count
/// **badge** is tinted with the vibe's color (same fill as the
/// `BRVibeRoomBanner` "Envoyer" pill — full color with black text, with
/// Mélancolie's 0.7 nuance). Badge hides at 0 and shows `"9+"` past 9.
public struct BRVibeChatButton: View {
    private let vibe: Vibe
    private let unreadCount: Int
    private let action: () -> Void

    public init(vibe: Vibe, unreadCount: Int, action: @escaping () -> Void) {
        self.vibe = vibe
        self.unreadCount = unreadCount
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            ZStack {
                Circle()
                    .fill(Color.brBgSurfaceElevated)
                    .frame(width: 40, height: 40)

                Image(systemName: "bubble.left.and.bubble.right.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.brTextPrimary)
            }
            .overlay(alignment: .topTrailing) {
                if self.unreadCount > 0 {
                    self.unreadBadge
                        .offset(x: 4, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("\(self.vibe.displayName) chat"))
        .accessibilityValue(Text(self.unreadCount > 0 ? "\(self.unreadCount) unread messages" : "No unread messages"))
    }

    private var unreadBadge: some View {
        Text(self.badgeText)
            .font(.system(size: 11, weight: .bold))
            .foregroundStyle(Color.brTextInverse)
            .padding(.horizontal, 6)
            .frame(minWidth: 18, minHeight: 18)
            .background(
                Capsule(style: .continuous)
                    .fill(self.vibe.color.opacity(self.vibe.swatchOpacity))
            )
            .overlay(
                Capsule(style: .continuous)
                    .strokeBorder(Color.brBgPrimary, lineWidth: 2)
            )
    }

    private var badgeText: String {
        self.unreadCount > 9 ? "9+" : "\(self.unreadCount)"
    }
}
