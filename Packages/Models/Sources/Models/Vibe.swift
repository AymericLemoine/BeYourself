import Foundation

/// The 8 vibes a user can tag their BeYourself with. Single source of truth for
/// the entire app — every layer (Models, API, DesignSystem, App) imports this
/// type. The enum holds *pure data* (strings + a hex color int) so it can
/// stay in the dep-free Models package; SwiftUI `Color` resolution lives in
/// a DesignSystem extension.
public enum Vibe: String, Codable, Hashable, CaseIterable, Sendable {
    case evasion
    case hype
    case focus
    case chill
    case drole
    case melancolie
    case inspire
    case random

    // MARK: - Display copy

    /// Display name shown in cells / pills / cards.
    public var displayName: String {
        switch self {
        case .evasion:    return "Relaxation"
        case .hype:       return "Hype"
        case .focus:      return "Focus"
        case .chill:      return "Chill"
        case .drole:      return "Funny"
        case .melancolie: return "Melancholy"
        case .inspire:    return "Inspired"
        case .random:     return "Random"
        }
    }

    /// Native Apple Color Emoji rendered inside swatches, cells, pills.
    public var emoji: String {
        switch self {
        case .evasion:    return "🌿"
        case .hype:       return "⚡"
        case .focus:      return "🎯"
        case .chill:      return "🛋️"
        case .drole:      return "😂"
        case .melancolie: return "🌧️"
        case .inspire:    return "✨"
        case .random:     return "🎲"
        }
    }

    /// Short "mood description" used as the cell subtitle (picker, cards).
    public var subtitle: String {
        switch self {
        case .evasion:    return "A laid-back moment"
        case .hype:       return "The vibe is rising"
        case .focus:      return "Locked in"
        case .chill:      return "Chill mode on"
        case .drole:      return "Endless laughs"
        case .melancolie: return "A softer kind of day"
        case .inspire:    return "Ideas are flowing"
        case .random:     return "Today's a mystery"
        }
    }

    // MARK: - Color (raw hex — DS extends with a SwiftUI Color property)

    /// RGB hex (e.g. `0x5DCAA5`). DesignSystem turns this into a `Color`.
    public var colorHex: UInt32 {
        switch self {
        case .evasion:    return 0x5DCAA5
        case .hype:       return 0xEF9F27
        case .focus:      return 0x378ADD
        case .chill:      return 0xED93B1
        case .drole:      return 0xFAC775
        case .melancolie: return 0x6B9DC9
        case .inspire:    return 0xAFA9EC
        case .random:     return 0x888780
        }
    }

    /// Per-vibe opacity multiplier — Mélancolie ships at 0.7 to signal its
    /// nuanced character.
    public var swatchOpacity: Double {
        self == .melancolie ? 0.7 : 1.0
    }

    // MARK: - Vibe Room banner copy

    /// "Intention" emoji used in the Vibe Room top banner (different from
    /// `emoji`, which is the vibe symbol).
    public var bannerEmoji: String {
        switch self {
        case .evasion:    return "🍃"
        case .hype:       return "🔥"
        case .focus:      return "💪"
        case .chill:      return "🛏️"
        case .drole:      return "😆"
        case .melancolie: return "🤍"
        case .inspire:    return "✨"
        case .random:     return "🎲"
        }
    }

    /// Banner title — collective action prompt adapted per vibe.
    public var bannerTitle: String {
        switch self {
        case .evasion:    return "Send a vibe to the group"
        case .hype:       return "Send energy to the group"
        case .focus:      return "Cheer the group on"
        case .chill:      return "Share the chill mood"
        case .drole:      return "Send a vibe to the group"
        case .melancolie: return "Send some support"
        case .inspire:    return "Send a spark to the group"
        case .random:     return "Drop a vibe to the group"
        }
    }

    // MARK: - SF Symbols (string names — no SwiftUI dep)

    /// SF Symbol matching the vibe's identity (cells, pills, cards).
    public var systemSymbol: String {
        switch self {
        case .evasion:    return "leaf.fill"
        case .hype:       return "bolt.fill"
        case .focus:      return "target"
        case .chill:      return "bed.double.fill"
        case .drole:      return "face.smiling.inverse"
        case .melancolie: return "cloud.rain.fill"
        case .inspire:    return "sparkles"
        case .random:     return "die.face.5"
        }
    }

    /// SF Symbol matching the Vibe Room banner intention.
    public var bannerSystemSymbol: String {
        switch self {
        case .evasion:    return "leaf"
        case .hype:       return "flame.fill"
        case .focus:      return "hand.thumbsup.fill"
        case .chill:      return "bed.double"
        case .drole:      return "face.smiling"
        case .melancolie: return "heart.fill"
        case .inspire:    return "sparkles"
        case .random:     return "die.face.5"
        }
    }
}
