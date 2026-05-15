import SwiftUI

/// Visual variants for `BRButton` — matches the Figma Button set (§8.11).
public enum BRButtonVariant: Sendable, CaseIterable {
    case primary
    case secondary
    case tertiary
    case destructive
    case pillCompact
    case icon

    public var backgroundColor: Color? {
        switch self {
        case .primary,
                .pillCompact:
            return .brTextPrimary
            
        case .secondary:
            return .brBgSurface
            
        case .icon:
            return .brBgSurfaceElevated
            
        case .tertiary,
                .destructive:
            return nil
        }
    }

    public var foregroundColor: Color {
        switch self {
        case .primary,
                .pillCompact:
            return .brTextInverse
            
        case .secondary,
                .tertiary,
                .icon:
            return .brTextPrimary
            
        case .destructive:
            return .brTextDestructive
        }
    }

    public var height: CGFloat {
        switch self {
        case .pillCompact:
            return 36
            
        default:
            return 44
        }
    }

    public var cornerRadius: CGFloat {
        switch self {
        case .tertiary,
                .destructive:
            return 0
            
        default:
            return BRRadius.pill
        }
    }

    public var horizontalPadding: CGFloat {
        switch self {
        case .primary,
                .secondary:
            return BRSpacing.lg
            
        case .tertiary,
                .destructive:
            return BRSpacing.md
            
        case .pillCompact:
            return 20

        case .icon:
            return 0
        }
    }

    public var textStyle: BRTextStyle {
        switch self {
        case .primary,
                .secondary,
                .destructive:
            return .bodyEmphasized
            
        case .tertiary:
            return .body
            
        case .pillCompact:
            return .captionEmphasized
            
        case .icon:
            return .body
        }
    }
}
