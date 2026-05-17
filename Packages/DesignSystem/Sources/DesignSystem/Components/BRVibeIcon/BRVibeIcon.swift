import SwiftUI
import Models

/// Renders the vibe's icon using a SF Symbol — no asset shipping required.
///
/// Two kinds:
/// - `.identity` — the vibe symbol shown on cells, pills, cards (e.g.
///   `leaf.fill` for Chill).
/// - `.banner`   — the banner-intention glyph shown on `BRVibeRoomBanner`
///   (e.g. `flame.fill` for Hype "Envoie de l'énergie au groupe").
///
/// The icon inherits the surrounding `foregroundStyle` — pair with
/// `.foregroundStyle(.white)` (or any color) at the call site to tint it.
public struct BRVibeIcon: View {
    public enum Kind: Sendable {
        case identity
        case banner
    }

    private let vibe: Vibe
    private let kind: Kind
    private let size: CGFloat

    public init(_ vibe: Vibe, kind: Kind = .identity, size: CGFloat) {
        self.vibe = vibe
        self.kind = kind
        self.size = size
    }

    public var body: some View {
        Image(systemName: self.symbol)
            .font(.system(size: self.size * 0.85, weight: .semibold))
            .frame(width: self.size, height: self.size)
            .accessibilityLabel(self.accessibilityLabel)
    }

    private var symbol: String {
        switch self.kind {
        case .identity: return self.vibe.systemSymbol
        case .banner:   return self.vibe.bannerSystemSymbol
        }
    }

    private var accessibilityLabel: String {
        switch self.kind {
        case .identity: return "Vibe \(self.vibe.displayName)"
        case .banner:   return "Envoyer une vibe \(self.vibe.displayName) au groupe"
        }
    }
}
