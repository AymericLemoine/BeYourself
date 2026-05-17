import SwiftUI
import DesignSystem
import Models

/// 1:1 chat screen reached by tapping a friend's tile in a Vibe Room
///
/// V1 implements the expanded header + message list + input bar. The
/// collapse-on-scroll header, sticker drawer, voice recording, photo preview
/// and reaction popover are deferred — the screen still composes from the
/// same DS primitives so they can be layered in later.
struct Chat1to1View: View {
    @ObservedObject var viewModel: Chat1to1ViewModel

    var body: some View {
        ZStack(alignment: .top) {
            BRVibeHalo(vibe: self.viewModel.vibe)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

            VStack(spacing: 0) {
                self.header
                self.messageList
                BRChatInputBar(
                    text: self.$viewModel.draft,
                    vibe: self.viewModel.vibe,
                    isStickerActive: self.viewModel.isStickerDrawerOpen,
                    onCamera: { self.viewModel.tapCamera() },
                    onToggleStickers: { self.viewModel.toggleStickerDrawer() },
                    onMicHold: { self.viewModel.tapMicHold() },
                    onSend: { Task { await self.viewModel.send() } }
                )
            }
        }
        .background(Color.brBgPrimary)
        .navigationBarBackButtonHidden(true)
        .task { await self.viewModel.load() }
    }

    // MARK: - Header (expanded)

    private var header: some View {
        VStack(spacing: 0) {
            HStack {
                self.roundButton(systemName: "chevron.left", action: self.viewModel.tapClose)
                Spacer()
                self.roundButton(systemName: "ellipsis", action: {})
            }
            .padding(.horizontal, 14)

            VStack(spacing: 10) {
                self.identityIcon
                    .padding(.top, 14)

                Text(self.viewModel.friend.username)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color.brTextPrimary)

                self.vibePill
            }
            .padding(.bottom, 22)
        }
    }

    /// Hero icon under the header. In a 1:1 chat this is the friend's
    /// avatar with a vibe-colored online dot; in the group chat (`isGroup`)
    /// it's the vibe's SF Symbol on a vibe-tinted disc — the conversation
    /// represents the whole room, not a single person.
    @ViewBuilder
    private var identityIcon: some View {
        if self.viewModel.isGroup {
            ZStack {
                Circle()
                    .fill(self.viewModel.vibe.color.opacity(0.20 * self.viewModel.vibe.swatchOpacity))
                    .frame(width: 64, height: 64)
                    .overlay(
                        Circle()
                            .strokeBorder(
                                self.viewModel.vibe.color.opacity(0.45 * self.viewModel.vibe.swatchOpacity),
                                lineWidth: 1
                            )
                    )
                Image(systemName: self.viewModel.vibe.systemSymbol)
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(self.viewModel.vibe.color.opacity(self.viewModel.vibe.swatchOpacity))
            }
        } else {
            ZStack(alignment: .bottomTrailing) {
                BRAvatar(
                    photoURL: self.viewModel.friend.avatar.url,
                    fallback: self.viewModel.friend.avatar.brFallback,
                    size: .feedHeader
                )
                .scaleEffect(64.0 / 36.0)
                .frame(width: 64, height: 64)

                Circle()
                    .fill(self.viewModel.vibe.color.opacity(self.viewModel.vibe.swatchOpacity))
                    .frame(width: 16, height: 16)
                    .overlay(Circle().stroke(Color.brBgPrimary, lineWidth: 3))
                    .offset(x: 2, y: 2)
            }
        }
    }

    private var vibePill: some View {
        HStack(spacing: 6) {
            Image(systemName: self.viewModel.vibe.systemSymbol)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(self.viewModel.vibe.color.opacity(self.viewModel.vibe.swatchOpacity))
            Text("from the \(self.viewModel.vibe.displayName) Room")
                .font(.system(size: 12))
                .foregroundStyle(Color.brTextPrimary.opacity(0.85))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 5)
        .background(
            Capsule(style: .continuous)
                .fill(self.viewModel.vibe.color.opacity(0.15 * self.viewModel.vibe.swatchOpacity))
        )
        .overlay(
            Capsule(style: .continuous)
                .strokeBorder(self.viewModel.vibe.color.opacity(0.30 * self.viewModel.vibe.swatchOpacity), lineWidth: 1)
        )
    }

    private func roundButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color.black.opacity(0.6)))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Messages

    @ViewBuilder
    private var messageList: some View {
        switch self.viewModel.state {
        case .idle, .loading:
            VStack(spacing: .zero) {
                Spacer()
                ProgressView().tint(.white)
                Spacer()
            }
                .frame(maxWidth: .infinity)
        case .error(let msg):
            VStack(spacing: 8) {
                Spacer()
                Text("Couldn't load this conversation")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.brTextPrimary)
                Text(msg)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.brTextSecondary)
                    .multilineTextAlignment(.center)
                Spacer()
            }
            .padding(.horizontal, 32)
        case .loaded(let messages):
            if messages.isEmpty {
                self.emptyState
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 10) {
                            ForEach(messages) { msg in
                                BRChatBubble(
                                    kind: msg.kind,
                                    side: msg.isFromMe ? .sent : .received,
                                    vibeColor: self.viewModel.vibe.color
                                        .opacity(self.viewModel.vibe.swatchOpacity)
                                )
                                .id(msg.id)
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                    }
                    .onChange(of: messages.count) { _, _ in
                        if let last = messages.last {
                            withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                        }
                    }
                }
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: self.viewModel.vibe.systemSymbol)
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(self.viewModel.vibe.color.opacity(self.viewModel.vibe.swatchOpacity))
            Text("No messages")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
            Text("You share the \(self.viewModel.vibe.displayName) vibe — say hi")
                .font(.system(size: 13))
                .foregroundStyle(Color.brTextSecondary)
                .multilineTextAlignment(.center)
            Spacer()
        }
        .padding(.horizontal, 40)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
