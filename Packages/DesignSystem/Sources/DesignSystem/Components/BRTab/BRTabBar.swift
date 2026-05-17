import SwiftUI

/// Floating BeYourself-style tab bar. Matches the Figma Tab Bar set (node 113:307).
///
/// - 4 selectable tabs (`BRTab`) — selected state is driven by a `Binding<BRTab>`.
/// - A center camera CTA (56pt white circle, black icon) that triggers `onCameraTap`.
///   The camera is not part of `BRTab` — it's a one-shot action.
/// - Floating pill background: `brBgSurfaceElevated` with a soft drop shadow.
/// - The `.profile` tab renders the current user's avatar — pass `profilePhotoURL`
///   (a network photo) and a `profileFallback` (initial + color) that's used
///   when the URL is nil or while the photo loads.
///
/// Sizing follows spec §8.1: pill height 64pt, internal horizontal padding 8pt.
public struct BRTabBar: View {
    @Binding private var selected: BRTab
    private let profilePhotoURL: URL?
    private let profileFallback: BRAvatarInitial
    private let notifiedTabs: Set<BRTab>
    private let onCameraTap: () -> Void

    public init(
        selected: Binding<BRTab>,
        profilePhotoURL: URL? = nil,
        profileFallback: BRAvatarInitial,
        notifiedTabs: Set<BRTab> = [],
        onCameraTap: @escaping () -> Void
    ) {
        self._selected = selected
        self.profilePhotoURL = profilePhotoURL
        self.profileFallback = profileFallback
        self.notifiedTabs = notifiedTabs
        self.onCameraTap = onCameraTap
    }

    public var body: some View {
        HStack(spacing: BRSpacing.xxs) {
            self.item(.home)
            self.item(.friends)
            self.cameraButton
            self.item(.memories)
            self.item(.profile)
        }
        .padding(.horizontal, BRSpacing.xs)
        .frame(height: 64)
        .background {
            Capsule(style: .continuous)
                .fill(Color.brBgSurfaceElevated.opacity(0.95))
        }
        .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 4)
    }

    private func item(_ tab: BRTab) -> some View {
        BRTabBarItem(
            tab: tab,
            isSelected: self.selected == tab,
            profilePhotoURL: self.profilePhotoURL,
            profileFallback: self.profileFallback,
            hasNotification: self.notifiedTabs.contains(tab),
            action: { self.selected = tab }
        )
    }

    private var cameraButton: some View {
        Button(action: self.onCameraTap) {
            Image(systemName: "camera.fill")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.brTextInverse)
                .frame(width: 56, height: 56)
                .background(Circle().fill(Color.brTextPrimary))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
    }
}
