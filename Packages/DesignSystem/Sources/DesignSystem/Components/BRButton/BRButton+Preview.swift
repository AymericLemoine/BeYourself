import SwiftUI

// MARK: - Variants × states grid

#Preview("Variants × States") {
    ScrollView {
        VStack(alignment: .leading, spacing: BRSpacing.lg) {
            ForEach(BRButtonVariant.allCases, id: \.self) { variant in
                VStack(alignment: .leading, spacing: BRSpacing.sm) {
                    BRText(label(for: variant), style: .caption, color: .brTextSecondary)
                    HStack(spacing: BRSpacing.md) {
                        stateCell("Default", isEnabled: true) {
                            sampleButton(variant: variant)
                        }
                        stateCell("Disabled", isEnabled: false) {
                            sampleButton(variant: variant)
                        }
                    }
                }
            }
        }
        .padding(BRSpacing.lg)
    }
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

// MARK: - Icon slot combinations

#Preview("Icon slots") {
    VStack(alignment: .leading, spacing: BRSpacing.md) {
        BRText("Primary", style: .caption, color: .brTextSecondary)
        BRButton("Suivre", style: .primary) {}
        BRButton("Suivre", style: .primary, leftIcon: "person.fill.badge.plus") {}
        BRButton("Suivre", style: .primary, rightIcon: "arrow.right") {}
        BRButton("Suivre", style: .primary,
                 leftIcon: "person.fill.badge.plus",
                 rightIcon: "arrow.right") {}

        BRText("Pill Compact", style: .caption, color: .brTextSecondary)
            .padding(.top, BRSpacing.md)
        BRButton("Activer", style: .pillCompact) {}
        BRButton("Activer", style: .pillCompact, leftIcon: "bell.fill") {}
    }
    .padding(BRSpacing.lg)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

// MARK: - Icon-only buttons

#Preview("Icon-only") {
    HStack(spacing: BRSpacing.md) {
        BRButton(icon: "paperplane.fill") {}
        BRButton(icon: "person.crop.circle.badge.plus") {}
        BRButton(icon: "square.and.arrow.up") {}
        BRButton(icon: "chevron.backward") {}
        BRButton(icon: "bell.fill") {}
    }
    .padding(BRSpacing.lg)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

// MARK: - Helpers (private to the preview file)

@ViewBuilder
private func sampleButton(variant: BRButtonVariant) -> some View {
    switch variant {
    case .icon:
        BRButton(icon: "paperplane.fill") {}
    default:
        BRButton("Label", style: variant) {}
    }
}

@ViewBuilder
private func stateCell<Content: View>(
    _ title: String,
    isEnabled: Bool,
    @ViewBuilder content: () -> Content
) -> some View {
    VStack(alignment: .leading, spacing: BRSpacing.xs) {
        BRText(title, style: .caption, color: .brTextTertiary)
        content().disabled(!isEnabled)
    }
}

private func label(for variant: BRButtonVariant) -> String {
    switch variant {
    case .primary:     return "Primary"
    case .secondary:   return "Secondary"
    case .tertiary:    return "Tertiary"
    case .destructive: return "Destructive"
    case .pillCompact: return "Pill Compact"
    case .icon:        return "Icon"
    }
}
