import SwiftUI
import Models

/// SwiftUI-bound display extensions on top of the data-only `Models.Vibe`.
///
/// The enum cases, copy, and `colorHex` live in `Models` so the entire app
/// can reference `Vibe` without pulling in DesignSystem. Here we just expose
/// the SwiftUI `Color` so DS components can paint with it.
public extension Vibe {
    /// The vibe's brand color as a SwiftUI `Color` — resolved from `colorHex`.
    /// Pair with `swatchOpacity` at the call site for Mélancolie's nuance.
    var color: Color {
        Color(hex: self.colorHex)
    }
}
