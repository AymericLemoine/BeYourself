import SwiftUI
import DesignSystem

/// Root container for the 4-tab navigation. Owns the selected-tab state,
/// switches between feature views, and floats `BRTabBar` above the content.
///
/// The feed is injected via a `@ViewBuilder` so the coordinator can wire its
/// own `FeedViewModel` (with closures back to navigation) without `RootTabView`
/// knowing anything about it. The other tabs are V1 placeholders, owned here
/// directly.
struct RootTabView<Feed: View>: View {
    @State private var selectedTab: BRTab = .home

    private let feed: () -> Feed
    private let onCameraTap: () -> Void

    init(
        @ViewBuilder feed: @escaping () -> Feed,
        onCameraTap: @escaping () -> Void
    ) {
        self.feed = feed
        self.onCameraTap = onCameraTap
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.brBgPrimary.ignoresSafeArea()
            self.currentTab
            self.tabBar
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var currentTab: some View {
        switch self.selectedTab {
        case .home:     self.feed()
        case .friends:  FriendsView()
        case .memories: MemoriesView()
        case .profile:  ProfileView()
        }
    }

    private var tabBar: some View {
        BRTabBar(
            selected: self.$selectedTab,
            profilePhotoURL: URL(string: "https://picsum.photos/seed/anyme-avatar/72/72"),
            profileFallback: BRAvatarInitial(initial: "A", color: .brBrandAvatarGreen),
            notifiedTabs: [.profile],
            onCameraTap: self.onCameraTap
        )
    }
}
