import SwiftUI

#Preview("Selected states") {
    VStack(spacing: BRSpacing.lg) {
        ForEach(BRTab.allCases, id: \.self) { tab in
            BRTabBarPreviewWrapper(initial: tab)
        }
    }
    .padding(BRSpacing.lg)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("With profile notification") {
    BRTabBarPreviewWrapper(initial: .home, notifiedTabs: [.profile])
        .padding(BRSpacing.lg)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brBgPrimary)
        .preferredColorScheme(.dark)
}

#Preview("On a feed background") {
    ZStack(alignment: .bottom) {
        // Fake feed gradient
        LinearGradient(
            colors: [Color(red: 0.4, green: 0.5, blue: 0.6),
                     Color(red: 0.1, green: 0.12, blue: 0.15)],
            startPoint: .top, endPoint: .bottom
        )
        .ignoresSafeArea()

        BRTabBarPreviewWrapper(initial: .home)
            .padding(.horizontal, BRSpacing.md)
            .padding(.bottom, BRSpacing.lg)
    }
    .preferredColorScheme(.dark)
}

// MARK: - Stateful wrapper so the previews can actually toggle selection

private struct BRTabBarPreviewWrapper: View {
    @State var selected: BRTab
    var notifiedTabs: Set<BRTab> = []

    init(initial: BRTab, notifiedTabs: Set<BRTab> = []) {
        self._selected = State(initialValue: initial)
        self.notifiedTabs = notifiedTabs
    }

    var body: some View {
        BRTabBar(
            selected: $selected,
            profilePhotoURL: URL(string: "https://picsum.photos/seed/anyme-avatar/48/48"),
            profileFallback: BRAvatarInitial(initial: "A", color: .brBrandAvatarGreen),
            notifiedTabs: notifiedTabs,
            onCameraTap: {}
        )
    }
}
