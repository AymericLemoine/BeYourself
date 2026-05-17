import SwiftUI
import Models

/// Surface banner used at the top of feature screens to signal a state or
/// prompt an action (e.g. "Active les notifications", "Découvre la vibe…").
///
/// Two variants matching the Figma `Banner` set (node 222:3466):
/// - `.alert` — bell icon + activation prompt
/// - `.vibeAnnouncement` — camera icon + post-prompt for the Vibe Pulse feature
///
/// Layout: `[emoji] [message — flex] [BRButton .pillCompact]` on a `brBgSurface`
/// card with radius `lg`. Message can be overridden; otherwise the variant's
/// default copy is used.
public struct BRBanner: View {
    private let variant: BRBannerVariant
    private let message: String
    private let action: () -> Void

    public init(
        variant: BRBannerVariant,
        message: String? = nil,
        action: @escaping () -> Void
    ) {
        self.variant = variant
        self.message = message ?? variant.defaultMessage
        self.action = action
    }

    public var body: some View {
        HStack(alignment: .center, spacing: BRSpacing.sm) {
            Image(systemName: self.variant.systemSymbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
                .frame(width: 24, height: 24)
                .accessibilityLabel(self.variant.actionLabel)

            Text(self.message)
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(Color.brTextPrimary)
                .lineLimit(2)
                .frame(maxWidth: .infinity, alignment: .leading)

            BRButton(self.variant.actionLabel, style: .pillCompact, action: self.action)
        }
        .padding(.horizontal, BRSpacing.sm)
        .padding(.vertical, BRSpacing.md)
        .background(
            RoundedRectangle(cornerRadius: BRRadius.lg, style: .continuous)
                .fill(Color.brBgSurface)
        )
    }
}
