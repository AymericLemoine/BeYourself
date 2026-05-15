import SwiftUI

// Color tokens — mirror the Figma design system (§2 of design-system.md).
// Dark-only: there is no light variant.

public extension Color {
    // MARK: Background
    /// `#000000` — main screen background, tab bar background.
    static let brBgPrimary         = Color(hex: 0x000000)
    /// `#1C1C1E` — cards, list groups, search bar.
    static let brBgSurface         = Color(hex: 0x1C1C1E)
    /// `#2C2C2E` — round icon buttons, floating pills.
    static let brBgSurfaceElevated = Color(hex: 0x2C2C2E)
    /// `rgba(0,0,0,0.4)` — photo overlays (timestamp, gradients).
    static let brBgOverlay         = Color.black.opacity(0.4)

    // MARK: Text
    /// `#FFFFFF` — titles, body, primary content.
    static let brTextPrimary       = Color(hex: 0xFFFFFF)
    /// `#8E8E93` — subtitles, placeholders, captions, timestamps.
    static let brTextSecondary     = Color(hex: 0x8E8E93)
    /// `#6E6E73` — section labels (FONCTIONNALITÉS, RÉGLAGES…).
    static let brTextTertiary      = Color(hex: 0x6E6E73)
    /// `#000000` — text on white primary buttons.
    static let brTextInverse       = Color(hex: 0x000000)
    /// `#FF3B30` — destructive actions (Se Déconnecter).
    static let brTextDestructive   = Color(hex: 0xFF3B30)

    // MARK: Brand
    /// `#FFE600` — invitation avatar fallback, brand accents.
    static let brBrandYellow       = Color(hex: 0xFFE600)
    /// `#5C7B2E` — default avatar-initial fallback.
    static let brBrandAvatarGreen  = Color(hex: 0x5C7B2E)

    // MARK: Accent
    /// `#1D9BF0` — verified checkmark badge.
    static let brAccentVerified    = Color(hex: 0x1D9BF0)
    /// `#FF3B30` — notification pastille.
    static let brAccentNotification = Color(hex: 0xFF3B30)

    // MARK: Border
    /// `#2C2C2E` — list row separators inside cards.
    static let brBorderDivider     = Color(hex: 0x2C2C2E)
    /// `rgba(255,255,255,0.08)` — very subtle outlines.
    static let brBorderSubtle      = Color.white.opacity(0.08)
    /// `#FFFFFF` — 2pt frame around the PIP photo.
    static let brBorderPhotoFrame  = Color.white

    // MARK: Avatar palette (hashed by username)
    static let brAvatarPaletteRed     = Color(hex: 0xE94B3C)
    static let brAvatarPalettePurple  = Color(hex: 0x7B61FF)
    static let brAvatarPaletteOrange  = Color(hex: 0xFF8C42)
    static let brAvatarPaletteGreen   = Color(hex: 0x00B894)
    static let brAvatarPaletteBlue    = Color(hex: 0x0984E3)
    static let brAvatarPaletteRedDeep = Color(hex: 0xD63031)

    // MARK: Vibe palette — render Mélancolie at 0.7 opacity at the usage site
    /// `#5DCAA5` — Chill 🌿
    static let brVibeChill      = Color(hex: 0x5DCAA5)
    /// `#EF9F27` — Hype ⚡
    static let brVibeHype       = Color(hex: 0xEF9F27)
    /// `#378ADD` — Focus 🎯
    static let brVibeFocus      = Color(hex: 0x378ADD)
    /// `#ED93B1` — Mou 🛋️
    static let brVibeMou        = Color(hex: 0xED93B1)
    /// `#FAC775` — Drôle 😂
    static let brVibeDrole      = Color(hex: 0xFAC775)
    /// `#6B9DC9` — Mélancolie 🌧️ — use at 0.7 opacity per design-system spec
    static let brVibeMelancolie = Color(hex: 0x6B9DC9)
    /// `#AFA9EC` — Inspiré ✨
    static let brVibeInspire    = Color(hex: 0xAFA9EC)
    /// `#888780` — Random 🎲
    static let brVibeRandom     = Color(hex: 0x888780)
}
