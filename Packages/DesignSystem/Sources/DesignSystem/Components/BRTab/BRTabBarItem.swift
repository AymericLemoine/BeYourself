import SwiftUI

/// A single tab inside `BRTabBar`. Renders icon (or avatar) + label, with a
/// rounded surface-pill background when selected (§8.1 of design-system.md).
struct BRTabBarItem: View {
    let tab: BRTab
    let isSelected: Bool
    let profileInitial: Character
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
                self.profileAvatar
            }

            if self.hasNotification {
                Circle()
                    .fill(Color.brAccentNotification)
                    .frame(width: 8, height: 8)
                    .offset(x: 2, y: -2)
            }
        }
    }

    private var profileAvatar: some View {
        ZStack {
            Circle().fill(Color.brBrandAvatarGreen)
            BRText(String(self.profileInitial), style: .captionEmphasized)
        }
        .frame(width: 24, height: 24)
    }
}
