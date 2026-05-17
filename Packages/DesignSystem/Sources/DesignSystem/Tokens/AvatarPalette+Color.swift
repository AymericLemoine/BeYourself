import SwiftUI
import Models

/// Bridges the data-layer `AvatarPalette` enum to the design-system palette
/// colors. Lives in DesignSystem (not the app target) so any DS component
/// — `BRAvatar`, `BRCareModeBanner`, etc. — can resolve a fallback chip
/// directly from a `User.avatar`.
public extension AvatarPalette {
    /// Resolves an `AvatarPalette` value to its concrete `Color`.
    var color: Color {
        switch self {
        case .userGreen: return .brBrandAvatarGreen
        case .red:       return .brAvatarPaletteRed
        case .purple:    return .brAvatarPalettePurple
        case .orange:    return .brAvatarPaletteOrange
        case .green:     return .brAvatarPaletteGreen
        case .blue:      return .brAvatarPaletteBlue
        case .redDeep:   return .brAvatarPaletteRedDeep
        }
    }
}

public extension Avatar {
    /// Fallback chip passed to `BRAvatar` when `url` is `nil` or while the
    /// photo loads.
    var brFallback: BRAvatarInitial {
        BRAvatarInitial(initial: self.initial, color: self.palette.color)
    }
}
