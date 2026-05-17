import SwiftUI
import DesignSystem
import Models

/// Home feed screen.
/// Matches the Figma home page (node 222:3329):
struct FeedView: View {
    @ObservedObject var viewModel: FeedViewModel

    var body: some View {
        VStack(spacing: .zero) {
            self.navBar
            self.feedTabs
            self.content
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brBgPrimary)
        .task {
            await self.viewModel.load()
        }
    }

    // MARK: - Nav Bar
    
    private var navBar: some View {
        ZStack {
            Text("BeYourself.")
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
        .padding(.bottom, BRSpacing.sm)
    }

    // MARK: - Segmented control friends of my friends
    
    // Should be a segmented control but currently the view is the same between both items
    private var feedTabs: some View {
        HStack(spacing: 22) {
            Button {
                self.viewModel.feedFilter = .mesAmis
            } label: {
                Text("My Friends")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(self.viewModel.feedFilter == .mesAmis ? Color.brTextPrimary : Color.brTextTertiary)
            }
            .buttonStyle(.plain)

            Button {
                self.viewModel.feedFilter = .amisDamis
            } label: {
                Text("Friends of Friends")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(self.viewModel.feedFilter == .amisDamis ? Color.brTextPrimary : Color.brTextTertiary)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, 18)
        .frame(maxWidth: .infinity, alignment: .center)
        .frame(height: 36)
        .padding(.bottom, BRSpacing.xxs)
    }

    // MARK: - Content area — renders state
    
    @ViewBuilder
    private var content: some View {
        switch self.viewModel.state {
        case .idle, .loading:
            // Didn't do a proper loading state as it is already in the BeYourself. app
            // And feed is already populated in order to not see a loading animation
            VStack(spacing: .zero) {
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
            Text("No BeYourselfs yet")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
            Text("Your friends' BeYourselfs will appear as soon as they post.")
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
            Text("Something went wrong")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
            Text(message)
                .font(.system(size: 13))
                .foregroundStyle(Color.brTextSecondary)
                .multilineTextAlignment(.center)
            Button("Try again") {
                Task { await self.viewModel.refresh() }
            }
            .foregroundStyle(Color.brTextPrimary)
            Spacer()
        }
        .padding(.horizontal, BRSpacing.lg)
    }

    private func feedList(_ rows: [PostRowDisplayViewModel]) -> some View {
        ScrollView {
            LazyVStack(spacing: BRSpacing.md) {
                self.careModeBanner
                    .padding(.horizontal, BRSpacing.md)

                self.publishStatusHeader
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

    /// Care Mode banner — shows above the publish/carousel slot when one
    /// or more friends are in Pattern Mélancolie. Renders nothing
    /// otherwise. Variant flips on the number of friends in pattern per
    /// `spec-care-mode.md` §5.2.
    @ViewBuilder
    private var careModeBanner: some View {
        let patterns = self.viewModel.careModePatterns
        if patterns.count == 1 {
            BRCareModeBanner(variant: .single(patterns[0])) {
                self.viewModel.tapCareModeBanner()
            }
        } else if patterns.count >= 2 {
            BRCareModeBanner(variant: .multi(patterns)) {
                self.viewModel.tapCareModeBanner()
            }
        }
    }

    /// Top-of-list slot — `BRBanner` inviting the user to post while they
    /// haven't yet today; a discreet confirmation text once they have.
    @ViewBuilder
    private var publishStatusHeader: some View {
        if self.viewModel.hasPostedToday, !self.viewModel.vibeRooms.isEmpty{
            self.vibePulseCarousel
        } else {
            BRBanner(variant: .vibeAnnouncement) {
                self.viewModel.tapPublishCTA()
            }
        }
    }

    /// Horizontal carousel of Vibe Room cards. Only one card per vibe with
    /// 3+ friends sharing it. Hidden when the user hasn't posted yet or no
    /// rooms are active.
    private var vibePulseCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: BRSpacing.xs) {
                ForEach(self.viewModel.vibeRooms) { room in
                    BRVibeRoomCard(
                        vibe: room.vibe,
                        avatars: room.avatars,
                        totalFriends: room.totalFriends
                    ) {
                        self.viewModel.openRoom(room)
                    }
                }
            }
            .padding(.horizontal, BRSpacing.sm)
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

}
