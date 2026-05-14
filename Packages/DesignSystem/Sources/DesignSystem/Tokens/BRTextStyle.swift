import SwiftUI

// Typography tokens (§3.1 of design-system.md).
//
// Each case bundles font (size + weight), line height, letter spacing, and case rule.
// Render via the `BRText` component — never set fonts manually in views.
public enum BRTextStyle: CaseIterable, Sendable {
    case logo
    case titleLarge
    case title
    case bodyEmphasized
    case body
    case bodySecondary
    case callout
    case caption
    case captionEmphasized
    case sectionLabel
    case tabLabel

    public var size: CGFloat {
        switch self {
        case .logo:              return 24
        case .titleLarge:        return 22
        case .title,
             .bodyEmphasized,
             .body:              return 17
        case .bodySecondary:     return 15
        case .callout:           return 16
        case .caption,
             .captionEmphasized,
             .sectionLabel:      return 13
        case .tabLabel:          return 11
        }
    }

    public var weight: Font.Weight {
        switch self {
        case .logo, .titleLarge:                                  return .bold
        case .title, .bodyEmphasized, .captionEmphasized,
             .sectionLabel:                                       return .semibold
        case .tabLabel:                                           return .medium
        case .body, .bodySecondary, .callout, .caption:           return .regular
        }
    }

    /// Pixel line-height. Convert to SwiftUI `lineSpacing` via `lineHeight - size`.
    public var lineHeight: CGFloat {
        switch self {
        case .logo, .titleLarge:                                  return 28
        case .title, .bodyEmphasized, .body:                      return 22
        case .bodySecondary:                                      return 20
        case .callout:                                            return 21
        case .caption, .captionEmphasized, .sectionLabel:         return 18
        case .tabLabel:                                           return 14
        }
    }

    /// Letter spacing in points (positive = wider, negative = tighter).
    public var tracking: CGFloat {
        switch self {
        case .logo, .titleLarge:    return -0.2
        case .captionEmphasized:    return 0.5
        case .sectionLabel:         return 1.2
        case .tabLabel:             return 0.2
        default:                    return 0
        }
    }

    /// Sentence case by default. Section labels render UPPERCASE.
    public var isUppercase: Bool {
        self == .sectionLabel
    }

    /// SwiftUI font — uses the system family (SF Pro). iOS auto-picks Display vs Text by size.
    public var font: Font {
        .system(size: size, weight: weight, design: .default)
    }
}
