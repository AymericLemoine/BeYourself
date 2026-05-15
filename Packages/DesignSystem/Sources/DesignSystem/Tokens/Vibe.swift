import SwiftUI

/// The 8 vibes a user can tag on their BeReal. Each vibe bundles its display
/// identity: emoji, color, name, and the "mood subtitle" used in pickers
/// and Vibe Pulse surfaces.
///
/// `Mélancolie` is the only vibe whose color should be rendered at reduced
/// opacity in usage — see ``swatchOpacity``.
public enum Vibe: String, CaseIterable, Hashable, Codable, Sendable {
    case chill
    case hype
    case focus
    case mou
    case drole
    case melancolie
    case inspire
    case random

    /// Native Apple Color Emoji — kept as fallback / accessibility hint only.
    /// UI surfaces render the image asset returned by ``iconName`` instead.
    public var emoji: String {
        switch self {
        case .chill:      return "🌿"
        case .hype:       return "⚡"
        case .focus:      return "🎯"
        case .mou:        return "🛋️"
        case .drole:      return "😂"
        case .melancolie: return "🌧️"
        case .inspire:    return "✨"
        case .random:     return "🎲"
        }
    }

    /// SF Symbol name used to render the vibe identity icon (cells, pills,
    /// cards). Loaded via `Image(systemName:)` — no asset shipping required.
    public var systemSymbol: String {
        switch self {
        case .chill:      return "leaf.fill"
        case .hype:       return "bolt.fill"
        case .focus:      return "scope"
        case .mou:        return "moon.zzz.fill"
        case .drole:      return "face.smiling.inverse"
        case .melancolie: return "cloud.rain.fill"
        case .inspire:    return "sparkles"
        case .random:     return "dice.fill"
        }
    }

    /// Capitalized French display name shown in the cell title and pill label.
    public var displayName: String {
        switch self {
        case .chill:      return "Chill"
        case .hype:       return "Hype"
        case .focus:      return "Focus"
        case .mou:        return "Mou"
        case .drole:      return "Drôle"
        case .melancolie: return "Mélancolie"
        case .inspire:    return "Inspiré"
        case .random:     return "Random"
        }
    }

    /// Short "mood description" used as the cell subtitle (Vibe picker sheet).
    public var subtitle: String {
        switch self {
        case .chill:      return "Une parenthèse posée"
        case .hype:       return "L'ambiance monte"
        case .focus:      return "On lâche rien"
        case .mou:        return "Mode canapé activé"
        case .drole:      return "Fous rires en série"
        case .melancolie: return "Une journée plus douce"
        case .inspire:    return "Les idées fusent"
        case .random:     return "Aujourd'hui c'est l'inconnu"
        }
    }

    /// Brand color of the vibe. Pair with ``swatchOpacity`` at the call site.
    public var color: Color {
        switch self {
        case .chill:      return .brVibeChill
        case .hype:       return .brVibeHype
        case .focus:      return .brVibeFocus
        case .mou:        return .brVibeMou
        case .drole:      return .brVibeDrole
        case .melancolie: return .brVibeMelancolie
        case .inspire:    return .brVibeInspire
        case .random:     return .brVibeRandom
        }
    }

    /// Per-vibe opacity multiplier — Mélancolie ships at 0.7 per spec to signal
    /// its nuanced character. Everywhere else returns 1.0.
    public var swatchOpacity: Double {
        self == .melancolie ? 0.7 : 1.0
    }

    /// Banner-specific emoji — *intention* glyph (e.g. 🍃 for Chill instead of
    /// 🌿 the vibe symbol). Kept as fallback / accessibility hint only; UI
    /// surfaces render the image asset returned by ``bannerIconName``.
    public var bannerEmoji: String {
        switch self {
        case .chill:      return "🍃"
        case .hype:       return "🔥"
        case .focus:      return "💪"
        case .mou:        return "🛏️"
        case .drole:      return "😆"
        case .melancolie: return "🤍"
        case .inspire:    return "✨"
        case .random:     return "🎲"
        }
    }

    /// SF Symbol name used to render the banner-intention icon on the
    /// `BRVibeRoomBanner`. Distinct from `systemSymbol` — this is the
    /// *intention* glyph (e.g. `flame.fill` for Hype "Envoie de l'énergie").
    public var bannerSystemSymbol: String {
        switch self {
        case .chill:      return "leaf.fill"
        case .hype:       return "flame.fill"
        case .focus:      return "hand.raised.fill"
        case .mou:        return "bed.double.fill"
        case .drole:      return "face.smiling"
        case .melancolie: return "heart"
        case .inspire:    return "sparkles"
        case .random:     return "dice"
        }
    }

    /// Banner title — collective action prompt adapted per vibe.
    public var bannerTitle: String {
        switch self {
        case .chill:      return "Envoie une vibe au groupe"
        case .hype:       return "Envoie de l'énergie au groupe"
        case .focus:      return "Encourage le groupe"
        case .mou:        return "Partage la flemme"
        case .drole:      return "Envoie une vibe au groupe"
        case .melancolie: return "Envoie un peu de soutien"
        case .inspire:    return "Envoie une étincelle au groupe"
        case .random:     return "Lance une vibe au groupe"
        }
    }
}
