import SwiftUI
import DesignSystem
import Models

/// Home feed screen — a pure function of `viewModel.state`.
/// Matches the Figma home page (node 222:3329):
/// status bar → nav bar (Home) → Mes Amis / Amis d'Amis tabs →
/// vibe-announcement banner → list of posts → floating tab bar.
struct FeedView: View {
    @ObservedObject var viewModel: FeedViewModel
    @State private var selectedTab: BRTab = .home
    @State private var feedFilter: FeedFilter = .mesAmis

    enum FeedFilter: Hashable {
        case mesAmis
        case amisDamis
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.brBgPrimary.ignoresSafeArea()
            VStack(spacing: 0) {
                self.navBar
                self.feedTabs
                self.content
            }
            self.floatingTabBar
        }
        .preferredColorScheme(.dark)
        .task { await self.viewModel.load() }
    }

    // MARK: - Nav Bar (BeReal. + send/bell pill)
    private var navBar: some View {
        ZStack {
            Text("BeReal.")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.brTextPrimary)
            HStack {
                Spacer()
                HStack(spacing: 0) {
                    Image(systemName: "paperplane.fill")
                        .frame(width: 40, height: 40)
                    Rectangle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 1, height: 20)
                    Image(systemName: "bell.fill")
                        .frame(width: 40, height: 40)
                }
                .foregroundStyle(Color.brTextPrimary)
                .background(
                    Capsule(style: .continuous).fill(Color.brBgSurfaceElevated)
                )
                .padding(.trailing, 14)
            }
        }
        .frame(height: 44)
    }

    // MARK: - Mes Amis / Amis d'Amis tabs
    private var feedTabs: some View {
        HStack(spacing: 22) {
            Button {
                self.feedFilter = .mesAmis
            } label: {
                Text("Mes Amis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(self.feedFilter == .mesAmis ? Color.brTextPrimary : Color.brTextTertiary)
            }
            .buttonStyle(.plain)

            Button {
                self.feedFilter = .amisDamis
            } label: {
                Text("Amis d'Amis")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(self.feedFilter == .amisDamis ? Color.brTextPrimary : Color.brTextTertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: 36)
    }

    // MARK: - Content area — renders state
    @ViewBuilder
    private var content: some View {
        switch self.viewModel.state {
        case .idle, .loading:
            VStack {
                Spacer()
                ProgressView().tint(.white)
                Spacer()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

        case .empty:
            self.emptyView

        case .error(let msg):
            self.errorView(msg)

        case .loaded(let rows):
            self.feedList(rows)
        }
    }

    private var emptyView: some View {
        VStack(spacing: BRSpacing.sm) {
            Spacer()
            Text("Pas encore de BeReal")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
            Text("Les BeReals de tes amis arrivent dès qu'ils publient.")
                .font(.system(size: 14))
                .foregroundStyle(Color.brTextSecondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, BRSpacing.lg)
    }

    private func errorView(_ message: String) -> some View {
        VStack(spacing: BRSpacing.sm) {
            Spacer()
            Text("Quelque chose s'est mal passé")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
            Text(message)
                .font(.system(size: 13))
                .foregroundStyle(Color.brTextSecondary)
                .multilineTextAlignment(.center)
            Button("Réessayer") {
                Task { await self.viewModel.refresh() }
            }
            .foregroundStyle(Color.brTextPrimary)
            Spacer()
        }
        .padding(.horizontal, BRSpacing.lg)
    }

    private func feedList(_ rows: [PostRowDisplayViewModel]) -> some View {
        ScrollView {
            VStack(spacing: BRSpacing.md) {
                BRBanner(variant: .vibeAnnouncement) {
                    self.viewModel.tapPublishCTA()
                }
                .padding(.horizontal, BRSpacing.md)

                ForEach(rows) { row in
                    self.postRow(row)
                        .padding(.horizontal, BRSpacing.md)
                }
                // breathing room for floating tab bar
                Color.clear.frame(height: 110)
            }
        }
    }

    // MARK: - Single post row — pure render from PostRowDisplayViewModel
    private func postRow(_ row: PostRowDisplayViewModel) -> some View {
        BRPostFeed(
            avatarPhotoURL: row.avatarPhotoURL,
            avatarFallback: row.avatarFallback,
            username: row.username,
            isVerified: row.isVerified,
            timestamp: row.timestamp,
            state: row.state,
            realmojiAvatarURLs: row.realmojiAvatarURLs,
            realmojiCount: row.realmojiCount,
            commentsCount: row.commentsCount,
            comments: row.comments,
            showsSideActions: true,
            sideActionsCommentBadge: row.sideActionsCommentBadge,
            onSendTap:     { self.viewModel.tapSend(row) },
            onCommentTap:  { self.viewModel.tapComment(row) },
            onRealmojiTap: { self.viewModel.tapRealmoji(row) },
            photo: { self.photoImage(row.photoURL) },
            pip:   { self.photoImage(row.pipURL) }
        )
        .contentShape(Rectangle())
        .onTapGesture { self.viewModel.openPost(row) }
    }

    private func photoImage(_ url: URL) -> some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                Rectangle().fill(Color.brBgSurfaceElevated)
            case .success(let image):
                image.resizable().scaledToFill()
            case .failure:
                Rectangle().fill(Color.brBgSurface)
            @unknown default:
                Rectangle().fill(Color.brBgSurfaceElevated)
            }
        }
    }

    // MARK: - Floating Tab Bar
    private var floatingTabBar: some View {
        BRTabBar(
            selected: self.$selectedTab,
            profilePhotoURL: URL(string: "https://picsum.photos/seed/anyme-avatar/72/72"),
            profileFallback: BRAvatarInitial(initial: "A", color: .brBrandAvatarGreen),
            notifiedTabs: [.profile],
            onCameraTap: { self.viewModel.tapPublishCTA() }
        )
    }
}
