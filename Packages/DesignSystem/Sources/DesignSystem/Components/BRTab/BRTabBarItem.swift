import SwiftUI

/// A single tab inside `BRTabBar`. Renders an icon (or the user's avatar for
/// `.profile`) + label, with a rounded surface-pill background when selected
/// (§8.1 of design-system.md).
///
/// For the `.profile` tab: shows `profilePhotoURL` when present, otherwise
/// falls back to the initial+color chip from `profileFallback`.
struct BRTabBarItem: View {
    let tab: BRTab
    let isSelected: Bool
    let profilePhotoURL: URL?
    let profileFallback: BRAvatarInitial
    let hasNotification: Bool
    let action: () -> Void

    var body: some View {
        Button(action: self.action) {
            VStack(spacing: 2) {
                self.iconView
                BRText(self.tab.title, style: .tabLabel)
            }
            .padding(.horizontal, BRSpacing.sm)
            .padding(.vertical, BRSpacing.xs)
            .background {
                if self.isSelected {
                    Capsule(style: .continuous)
                        .fill(Color.brBgSurface.opacity(0.6))
                }
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var iconView: some View {
        ZStack(alignment: .topTrailing) {
            switch self.tab {
            case .home, .friends, .memories:
                Image(systemName: self.tab.systemImage ?? "")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Color.brTextPrimary)
                    .frame(width: 24, height: 24)

            case .profile:
                BRAvatar(
                    photoURL: self.profilePhotoURL,
                    fallback: self.profileFallback,
                    size: .tabBar
                )
            }

            if self.hasNotification {
                Circle()
                    .fill(Color.brAccentNotification)
                    .frame(width: 8, height: 8)
                    .offset(x: 2, y: -2)
            }
        }
    }
}
