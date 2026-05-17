import SwiftUI
import Models

/// Care Mode banner shown on the home feed when the user has one or more
/// friends in Pattern Mélancolie. Implements the two Figma variants of
/// `CareModeBanner` (component-set in `spec-care-mode.md` §5.2):
///
/// - `.single` — one friend → avatar + name + `Message` CTA → opens the
///   1:1 chat with that friend.
/// - `.multi`  — 2+ friends → avatar stack + count + `View` CTA → opens a
///   sheet listing every friend in pattern.
///
/// Mélancolie-tinted (color/care-banner/bg = mélancolie @ 10 %, border @ 20 %,
/// CTA @ 70 % per spec §3.1).
public struct BRCareModeBanner: View {
    public enum Variant {
        case single(FriendInCarePattern)
        case multi([FriendInCarePattern])
    }

    private let variant: Variant
    private let action: () -> Void

    public init(variant: Variant, action: @escaping () -> Void) {
        self.variant = variant
        self.action = action
    }

    // MARK: - Tokens

    private var melColor: Color { Vibe.melancolie.color }
    private var melOpacity: Double { Vibe.melancolie.swatchOpacity }

    public var body: some View {
        HStack(spacing: 10) {
            self.leadingAvatar
            self.titleStack
                .frame(maxWidth: .infinity, alignment: .leading)
            self.cta
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(self.melColor.opacity(0.10))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(self.melColor.opacity(0.20), lineWidth: 1)
        )
    }

    // MARK: - Leading avatar / stack

    @ViewBuilder
    private var leadingAvatar: some View {
        switch self.variant {
        case .single(let friend):
            self.singleAvatar(for: friend)
        case .multi(let friends):
            self.avatarStack(for: friends)
        }
    }

    private func singleAvatar(for friend: FriendInCarePattern) -> some View {
        ZStack(alignment: .bottomTrailing) {
            BRAvatar(
                photoURL: friend.user.avatar.url,
                fallback: friend.user.avatar.brFallback,
                size: .feedHeader
            )
            .scaleEffect(38.0 / 36.0)
            .frame(width: 38, height: 38)

            self.vibeBadge
                .offset(x: 2, y: 2)
        }
        .frame(width: 46, height: 46)
    }

    private func avatarStack(for friends: [FriendInCarePattern]) -> some View {
        let displayed = Array(friends.prefix(2))
        return ZStack(alignment: .bottomTrailing) {
            ForEach(Array(displayed.enumerated()), id: \.element.id) { index, friend in
                BRAvatar(
                    photoURL: friend.user.avatar.url,
                    fallback: friend.user.avatar.brFallback,
                    size: .feedHeader
                )
                .scaleEffect(30.0 / 36.0)
                .frame(width: 30, height: 30)
                .overlay(
                    Circle().stroke(Color.brBgPrimary, lineWidth: index == 0 ? 0 : 2)
                )
                .offset(x: CGFloat(index) * 16, y: 4)
            }

            self.vibeBadge
                .offset(x: 0, y: 0)
        }
        .frame(width: 50, height: 46)
    }

    private var vibeBadge: some View {
        ZStack {
            Circle().fill(Color.black)
                .frame(width: 18, height: 18)
            Text("🌧️")
                .font(.system(size: 11))
        }
    }

    // MARK: - Title + subtitle

    private var titleStack: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(self.title)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.brTextPrimary)
                .lineLimit(2)
            Text(self.subtitle)
                .font(.system(size: 11))
                .foregroundStyle(Color.white.opacity(0.6))
                .lineLimit(2)
        }
    }

    private var title: String {
        switch self.variant {
        case .single(let friend):
            return "\(friend.user.username) is having a softer kind of day"
        case .multi(let friends):
            return "\(friends.count) friends are having a softer day today"
        }
    }

    private var subtitle: String {
        switch self.variant {
        case .single:
            return "A message can make a difference"
        case .multi(let friends):
            let names = friends.prefix(2).map(\.user.username).joined(separator: " and ")
            return "\(names) · A word would mean a lot"
        }
    }

    // MARK: - CTA

    private var cta: some View {
        Button(action: self.action) {
            Text(self.ctaLabel)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Color.brTextPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background(
                    Capsule(style: .continuous)
                        .fill(self.melColor.opacity(0.70 * self.melOpacity))
                )
        }
        .buttonStyle(.plain)
    }

    private var ctaLabel: String {
        switch self.variant {
        case .single: return "Message"
        case .multi:  return "View"
        }
    }
}
