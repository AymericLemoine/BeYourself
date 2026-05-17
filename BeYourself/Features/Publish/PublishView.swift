import SwiftUI
import DesignSystem
import Models

/// Review-and-send screen shown after the user "captures" a BeYourself. Pure
/// function of `viewModel.state`. Per the case-study scope the camera is not
/// wired up — we render a default illustration shipped in the DesignSystem
/// package. Only the Vibe pill and the Envoyer CTA are interactive.
struct PublishView: View {
    @ObservedObject var viewModel: PublishViewModel

    var body: some View {
        ZStack(alignment: .top) {
            Color.brBgPrimary.ignoresSafeArea()
            VStack(spacing: .zero) {
                self.navBar
                self.photoBlock
                    .padding(.horizontal, BRSpacing.sm)
                    .padding(.top, BRSpacing.md)
                    .padding(.bottom, BRSpacing.lg)
                self.cta
            }
            if self.viewModel.phase == .publishing {
                self.publishingOverlay
            }
        }
        .preferredColorScheme(.dark)
        .sheet(isPresented: self.$viewModel.isVibeSheetPresented) {
            BRVibePickerSheet(
                selected: self.viewModel.draft.vibe,
                onSelect: { vibe in self.viewModel.selectVibe(vibe) },
                onClear:  { self.viewModel.clearVibe() }
            )
        }
    }

    // MARK: - Nav bar
    
    private var navBar: some View {
        ZStack {
            Text("BeYourself.")
                .font(.system(size: 24, weight: .bold))
                .foregroundStyle(Color.brTextPrimary)
            HStack {
                Button(action: self.viewModel.tapClose) {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color.brTextPrimary)
                        .frame(width: 36, height: 36)
                        .background(Circle().fill(Color.brBgSurface))
                }
                .buttonStyle(.plain)
                Spacer()
            }
            .padding(.horizontal, 14)
        }
        .frame(height: 44)
    }

    // MARK: - Photo block with action stack overlay
    
    private var photoBlock: some View {
        BRPostPhoto(
            photo: {
                Image("BeYourself/Back", bundle: DesignSystemBundle.bundle)
                    .resizable()
                    .scaledToFill()
            },
            pip: {
                Image("BeYourself/Front", bundle: DesignSystemBundle.bundle)
                    .resizable()
                    .scaledToFill()
            }
        )
        .overlay(alignment: .topTrailing) { self.closePhotoBadge }
        .overlay(alignment: .bottomTrailing) { self.actionStack }
    }

    private var closePhotoBadge: some View {
        Button(action: self.viewModel.tapClose) {
            Image(systemName: "xmark")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
                .frame(width: 30, height: 30)
                .background(Circle().fill(Color.black.opacity(0.4)))
                .padding(BRSpacing.sm)
        }
    }

    private var actionStack: some View {
        VStack(alignment: .trailing, spacing: BRSpacing.xs) {
            self.iconCircle("person.fill.badge.plus") {}
            self.audiencePill
            BRVibePill(vibe: self.viewModel.draft.vibe) {
                self.viewModel.tapVibe()
            }
        }
        .padding(BRSpacing.sm)
    }

    private var audiencePill: some View {
        let audience = self.viewModel.draft.audience
        return self.labelPill(
            icon: audience.sfSymbol,
            text: audience.label,
            action: { self.viewModel.toggleAudience() }
        )
    }

    private func iconCircle(
        _ symbol: String,
        tint: Color = .brTextPrimary,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color.brBgSurface.opacity(0.85)))
                .overlay(Circle().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func labelPill(
        icon: String,
        text: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: BRSpacing.xxs) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                Text(text)
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(Color.brTextPrimary)
            .padding(.horizontal, BRSpacing.sm)
            .frame(height: 36)
            .background(Capsule().fill(Color.brBgSurface.opacity(0.85)))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    // MARK: - Send CTA
    
    private var cta: some View {
        Button(action: self.viewModel.tapSend) {
            HStack(spacing: BRSpacing.xs) {
                Text("SEND")
                    .font(.system(size: 30, weight: .bold))
                    .tracking(1)
                Image(systemName: "play.fill")
                    .font(.system(size: 22, weight: .semibold))
            }
            .foregroundStyle(Color.brTextPrimary)
            .frame(maxWidth: .infinity)
            .frame(height: 60)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(self.viewModel.phase == .publishing)
        .opacity(self.viewModel.phase == .publishing ? 0.4 : 1.0)
        .padding(.bottom, BRSpacing.md)
    }

    // MARK: - Publishing overlay
    
    // Didn't do a proper loading animation as the BeYourself. app already have one
    private var publishingOverlay: some View {
        ZStack {
            Color.black.opacity(0.55).ignoresSafeArea()
            ProgressView()
                .tint(.white)
                .scaleEffect(1.4)
        }
        .transition(.opacity)
    }
}
