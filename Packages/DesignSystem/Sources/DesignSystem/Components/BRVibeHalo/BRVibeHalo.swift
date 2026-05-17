import SwiftUI
import Models

/// Full-screen background "halo" tinted with a vibe's color. Used as the
/// backdrop of a Vibe Room so each room feels distinct without changing the
/// rest of the chrome.
///
/// Layout: a radial gradient anchored to the top of the screen (where the
/// banner sits), fading into `Color.brBgPrimary` past ~55% of the height.
/// Mélancolie's 0.7 nuance is automatically applied so the halo doesn't
/// overpower the screen.
public struct BRVibeHalo: View {
    private let vibe: Vibe

    public init(vibe: Vibe) {
        self.vibe = vibe
    }

    public var body: some View {
        GeometryReader { proxy in
            let tint = self.vibe.color.opacity(0.35 * self.vibe.swatchOpacity)
            ZStack {
                Color.brBgPrimary
                RadialGradient(
                    gradient: Gradient(stops: [
                        .init(color: tint,                       location: 0.0),
                        .init(color: tint.opacity(0.4),          location: 0.35),
                        .init(color: Color.brBgPrimary.opacity(0), location: 0.85)
                    ]),
                    center: .init(x: 0.5, y: 0.05),
                    startRadius: 0,
                    endRadius: proxy.size.height * 0.75
                )
            }
        }
        .ignoresSafeArea()
    }
}

public extension View {
    /// Paints a vibe-tinted halo behind the receiver. Convenience wrapper
    /// around `BRVibeHalo`.
    func brVibeHalo(_ vibe: Vibe) -> some View {
        self.background(BRVibeHalo(vibe: vibe))
    }
}
