import CoreGraphics

/// Controls the corner radii of a `BRVibeCell`. Use to compose a stack of
/// cells where the first and last cells round the outer corners while the
/// inner cells keep tight 4pt corners.
///
/// ```swift
/// VStack(spacing: 1) {
///     BRVibeCell(vibe: .chill,      isSelected: false, position: .first)  { }
///     BRVibeCell(vibe: .hype,       isSelected: false, position: .middle) { }
///     BRVibeCell(vibe: .focus,      isSelected: true,  position: .last)   { }
/// }
/// ```
public enum BRVibeCellPosition: Sendable {
    /// Single cell — all 4 corners are rounded to `BRRadius.lg` (14pt).
    case standalone
    /// First cell of a stack — top corners 14, bottom 4.
    case first
    /// Inner cell — all 4 corners tight (4pt).
    case middle
    /// Last cell of a stack — top 4, bottom corners 14.
    case last
}

extension BRVibeCellPosition {
    /// `(topLeading, topTrailing, bottomLeading, bottomTrailing)` in points.
    var corners: (CGFloat, CGFloat, CGFloat, CGFloat) {
        let big: CGFloat = 14
        let tight: CGFloat = 4
        switch self {
        case .standalone: return (big, big, big, big)
        case .first:      return (big, big, tight, tight)
        case .middle:     return (tight, tight, tight, tight)
        case .last:       return (tight, tight, big, big)
        }
    }
}
