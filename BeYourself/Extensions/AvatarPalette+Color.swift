import SwiftUI
import DesignSystem
import Models

extension AvatarPalette {
    /// Resolves an `AvatarPalette` value (data layer) to its concrete
    /// `Color` from the design system.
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

extension Avatar {
    /// Fallback chip passed to `BRAvatar` when `url` is `nil` or while the photo loads.
    var brFallback: BRAvatarInitial {
        BRAvatarInitial(initial: self.initial, color: self.palette.color)
    }
}
