import SwiftUI

/// One BeYourself tile in the Vibe Room grid — a 3:4 photo + small PIP overlay
/// and a bottom strip carrying the friend's avatar, username, an optional
/// unread-DM badge tinted with the room's vibe color, and a chevron.
///
/// When `pageCount > 1` the tile becomes a horizontal carousel (paging
/// `TabView`), with story-style segment indicators at the top mirroring the
/// current page and a `BRMultiBadgePill` in the top-trailing showing the
/// total number of extra BeYourselfs. This matches the Figma `VibeRoomGridCell`
/// component-set's `photos=multi-*` variants.
///
/// Photo + PIP are `(Int) -> View` builders so the design system stays
/// networking-agnostic — the caller looks up the right URL for the given
/// page index.
public struct BRVibeRoomTile<Photo: View, PIP: View>: View {
    private let username: String
    private let avatarPhotoURL: URL?
    private let avatarFallback: BRAvatarInitial
    private let unreadCount: Int
    private let badgeColor: Color
    /// Total BeYourselfs this friend posted in this vibe today. Defaults to 1.
    /// When > 1 the tile renders as a paging carousel with story segments
    /// + multi badge.
    private let pageCount: Int
    private let photo: (Int) -> Photo
    private let pip: (Int) -> PIP
    private let action: () -> Void

    @State private var currentPage: Int = 0

    public init(
        username: String,
        avatarPhotoURL: URL?,
        avatarFallback: BRAvatarInitial,
        unreadCount: Int,
        badgeColor: Color,
        pageCount: Int = 1,
        @ViewBuilder photo: @escaping (Int) -> Photo,
        @ViewBuilder pip: @escaping (Int) -> PIP,
        action: @escaping () -> Void
    ) {
        self.username = username
        self.avatarPhotoURL = avatarPhotoURL
        self.avatarFallback = avatarFallback
        self.unreadCount = unreadCount
        self.badgeColor = badgeColor
        self.pageCount = max(1, pageCount)
        self.photo = photo
        self.pip = pip
        self.action = action
    }

    /// Visual cap from spec §4.1 — the segment bar maxes out at 4 segments
    /// (and the badge maxes out at `+4`) so a hyperactive friend can't take
    /// over the grid. The truth is still preserved by `pageCount`.
    private static var segmentCap: Int { 4 }

    private var isMulti: Bool { self.pageCount > 1 }
    private var displayedSegments: Int { min(self.pageCount, Self.segmentCap) }
    private var additionalCount: Int { self.pageCount - 1 }

    public var body: some View {
        Button(action: self.action) {
            self.content
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var content: some View {
        GeometryReader { proxy in
            ZStack {
                if self.isMulti {
                    self.carousel(size: proxy.size)
                } else {
                    self.page(at: 0, size: proxy.size)
                }
            }
            .overlay(alignment: .top) {
                if self.isMulti {
                    self.storySegments
                        .padding(.horizontal, 7)
                        .padding(.top, 7)
                }
            }
            .overlay(alignment: .topTrailing) {
                if self.isMulti {
                    BRMultiBadgePill(count: self.additionalCount)
                        .padding(.top, 14)
                        .padding(.trailing, 7)
                }
            }
            .overlay(alignment: .bottom) { self.bottomStrip }
            .clipShape(RoundedRectangle(cornerRadius: BRRadius.lg, style: .continuous))
        }
        .aspectRatio(3.0 / 4.0, contentMode: .fit)
    }

    // MARK: - Carousel

    @ViewBuilder
    private func carousel(size: CGSize) -> some View {
        #if os(iOS)
        TabView(selection: self.$currentPage) {
            ForEach(0..<self.pageCount, id: \.self) { i in
                self.page(at: i, size: size).tag(i)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        #else
        // macOS preview fallback — no paging style available; just show the
        // first page. The app only targets iOS; this keeps the package
        // multi-platform clean for tests / SwiftUI previews on macOS.
        self.page(at: 0, size: size)
        #endif
    }

    @ViewBuilder
    private func page(at index: Int, size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            self.photo(index)
                .frame(width: size.width, height: size.height)
                .clipped()

            self.pipView(at: index)
                // Push PIP down so it doesn't collide with the story segments
                // band when multi-BeYourselfs is active.
                .padding(.top, self.isMulti ? 16 : BRSpacing.xs)
                .padding(.leading, BRSpacing.xs)
        }
    }

    private func pipView(at index: Int) -> some View {
        self.pip(index)
            .frame(width: 48, height: 64)
            .clipShape(RoundedRectangle(cornerRadius: BRRadius.sm, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: BRRadius.sm, style: .continuous)
                    .strokeBorder(Color.brBorderPhotoFrame, lineWidth: 1.5)
            )
    }

    // MARK: - Story segments

    private var storySegments: some View {
        HStack(spacing: 4) {
            ForEach(0..<self.displayedSegments, id: \.self) { i in
                Capsule(style: .continuous)
                    .fill(Color.white.opacity(i == min(self.currentPage, self.displayedSegments - 1) ? 1.0 : 0.4))
                    .frame(height: 3)
            }
        }
    }

    // MARK: - Bottom strip (avatar + username + optional badge + chevron)

    private var bottomStrip: some View {
        HStack(spacing: BRSpacing.xs) {
            BRAvatar(
                photoURL: self.avatarPhotoURL,
                fallback: self.avatarFallback,
                size: .mini
            )

            Text(self.username)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
                .lineLimit(1)

            Spacer(minLength: 4)

            if self.unreadCount > 0 {
                self.unreadBadge
            }

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.brTextSecondary)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.black.opacity(0.55))
    }

    private var unreadBadge: some View {
        Text(self.unreadCount > 9 ? "9+" : "\(self.unreadCount)")
            .font(.system(size: 12, weight: .bold))
            .foregroundStyle(Color.brTextInverse)
            .padding(.horizontal, 8)
            .frame(minWidth: 22, minHeight: 22)
            .background(
                Capsule(style: .continuous)
                    .fill(self.badgeColor)
            )
    }
}
