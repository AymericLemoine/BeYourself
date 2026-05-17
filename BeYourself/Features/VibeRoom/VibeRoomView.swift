import SwiftUI
import DesignSystem
import Models

/// Detail screen for one Vibe Room. Reached by tapping a card in the home
/// feed's Vibe Pulse carousel.
///
/// Layout (top to bottom):
/// - Action row — close X (left), chat button (right)
/// - Hero — big vibe emoji + title + "subtitle · N amis"
/// - `BRVibeRoomBanner` — vibe-tinted invite to send a collective message
/// - 2-column grid of `BRVibeRoomTile` (each friend's BeYourself)
///
/// The screen background is a vibe-tinted halo (`brVibeHalo`) so each room
/// feels distinct without the rest of the chrome changing.
struct VibeRoomView: View {
    @ObservedObject var viewModel: VibeRoomViewModel

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: BRSpacing.sm),
        GridItem(.flexible(), spacing: BRSpacing.sm)
    ]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: BRSpacing.md) {
                self.actionRow
                self.hero
                    .padding(.horizontal, BRSpacing.md)

                BRVibeRoomBanner(vibe: self.viewModel.room.vibe) {
                    self.viewModel.tapGroupChat()
                }
                .padding(.horizontal, BRSpacing.md)

                self.grid
                    .padding(.horizontal, BRSpacing.md)

                // breathing room for the floating tab bar
                Color.clear.frame(height: 110)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .brVibeHalo(self.viewModel.room.vibe)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Action row (top)

    private var actionRow: some View {
        HStack(alignment: .center, spacing: BRSpacing.xs) {
            self.closeButton

            Spacer(minLength: 0)

            BRVibeChatButton(
                vibe: self.viewModel.room.vibe,
                unreadCount: self.viewModel.room.unreadMessageCount
            ) {
                self.viewModel.tapGroupChat()
            }
        }
        .padding(.horizontal, BRSpacing.md)
        .padding(.top, BRSpacing.xs)
    }

    private var closeButton: some View {
        Button {
            self.viewModel.tapClose()
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color.brBgSurfaceElevated))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Hero (centered: emoji + title + subtitle · N amis)

    private var hero: some View {
        VStack(spacing: BRSpacing.xs) {
            BRVibeIcon(self.viewModel.room.vibe, size: 44)
                .foregroundStyle(self.viewModel.room.vibe.color.opacity(self.viewModel.room.vibe.swatchOpacity))

            Text(self.viewModel.room.vibe.displayName)
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.brTextPrimary)

            Text("\(self.viewModel.room.vibe.subtitle) · \(self.viewModel.room.participants.count) friends")
                .font(.system(size: 14))
                .foregroundStyle(Color.brTextSecondary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Grid

    private var grid: some View {
        LazyVGrid(columns: self.columns, spacing: BRSpacing.sm) {
            ForEach(self.viewModel.room.members) { member in
                BRVibeRoomTile(
                    username: member.user.username,
                    avatarPhotoURL: member.user.avatar.url,
                    avatarFallback: member.user.avatar.brFallback,
                    unreadCount: member.unreadDmCount,
                    badgeColor: self.viewModel.room.vibe.color,
                    pageCount: member.beyourselfs.count,
                    photo: { index in
                        self.photoImage(member.beyourselfs[index].photoUrl)
                    },
                    pip: { index in
                        self.photoImage(member.beyourselfs[index].pipUrl)
                    }
                ) {
                    self.viewModel.tapDM(member.user)
                }
            }
        }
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
