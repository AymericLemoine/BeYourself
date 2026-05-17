import SwiftUI

/// BeYourself-styled button. Matches the Figma Button set (node 81:125).
///
/// Two initializers:
/// - **Label** (with optional left/right SF Symbol icons): `BRButton("Suivre", style: .primary) { ... }`
/// - **Icon-only** (44×44 round button): `BRButton(icon: "paperplane.fill") { ... }`
///
/// State handling:
/// - **Pressed** → opacity 0.7 (via internal `ButtonStyle`)
/// - **Disabled** → opacity 0.4 (driven by `.disabled()` / `@Environment(\.isEnabled)`)
public struct BRButton: View {
    
    public enum Content {
        case label(String, leftIcon: String?, rightIcon: String?)
        case icon(String)
    }
    
    private let content: Content
    private let variant: BRButtonVariant
    private let action: () -> Void
    
    // MARK: - Init: label button (Primary / Secondary / Tertiary / Destructive / PillCompact)
    public init(
        _ label: String,
        style: BRButtonVariant = .primary,
        leftIcon: String? = nil,
        rightIcon: String? = nil,
        action: @escaping () -> Void
    ) {
        precondition(style != .icon, "Use `BRButton(icon:action:)` for the icon-only variant.")
        self.content = .label(label, leftIcon: leftIcon, rightIcon: rightIcon)
        self.variant = style
        self.action = action
    }
    
    // MARK: - Init: icon-only button
    public init(
        icon systemName: String,
        style: BRButtonVariant = .icon,
        action: @escaping () -> Void
    ) {
        self.content = .icon(systemName)
        self.variant = style
        self.action = action
    }
    
    public var body: some View {
        Button(action: self.action) {
            self.buttonContent
        }
        .buttonStyle(BRPressStyle())
    }
    
    @ViewBuilder
    private var buttonContent: some View {
        switch self.content {
        case let .label(text, leftIcon, rightIcon):
            HStack(spacing: BRSpacing.xs) {
                if let leftIcon { self.icon(leftIcon) }
                BRText(text, style: self.variant.textStyle,
                       color: self.variant.foregroundColor)
                if let rightIcon { self.icon(rightIcon) }
            }
            .frame(height: self.variant.height)
            .padding(.horizontal, self.variant.horizontalPadding)
            .background(self.backgroundShape)
            
        case let .icon(systemName):
            self.icon(systemName, size: 22)
                .frame(width: self.variant.height, height: self.variant.height)
                .background(self.backgroundShape)
        }
    }
    
    private func icon(_ systemName: String, size: CGFloat = 22) -> some View {
        Image(systemName: systemName)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(self.variant.foregroundColor)
    }
    
    @ViewBuilder
    private var backgroundShape: some View {
        if let bg = self.variant.backgroundColor {
            Capsule(style: .continuous).fill(bg)
        }
    }
}

// MARK: - Press / disabled state

/// Internal — implements pressed (opacity 0.7) and disabled (opacity 0.4) per spec §10.1.
private struct BRPressStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(self.opacity(pressed: configuration.isPressed))
            .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
    }
    
    private func opacity(pressed: Bool) -> Double {
        guard self.isEnabled else { return 0.4 }
        return pressed ? 0.7 : 1.0
    }
}
