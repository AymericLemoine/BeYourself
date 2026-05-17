import SwiftUI

#Preview("All styles") {
    ScrollView {
        VStack(alignment: .leading, spacing: BRSpacing.md) {
            ForEach(Array(BRTextStyle.allCases.enumerated()), id: \.offset) { _, style in
                HStack(alignment: .firstTextBaseline, spacing: BRSpacing.md) {
                    BRText(label(for: style), style: .caption, color: .brTextSecondary)
                        .frame(width: 160, alignment: .leading)
                    BRText(sample(for: style), style: style)
                }
            }
        }
        .padding(BRSpacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Color variants") {
    VStack(alignment: .leading, spacing: BRSpacing.sm) {
        BRText("Primary text", style: .body)
        BRText("Secondary text", style: .body, color: .brTextSecondary)
        BRText("Tertiary text", style: .body, color: .brTextTertiary)
        BRText("Destructive action", style: .bodyEmphasized, color: .brTextDestructive)
        BRText("Inverse on white", style: .bodyEmphasized, color: .brTextInverse)
            .padding(.horizontal, BRSpacing.md)
            .padding(.vertical, BRSpacing.xs)
            .background(Color.brTextPrimary, in: Capsule())
    }
    .padding(BRSpacing.lg)
    .frame(maxWidth: .infinity, alignment: .leading)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

// MARK: - Preview helpers

private func label(for style: BRTextStyle) -> String {
    switch style {
    case .logo:               return "type/logo"
    case .titleLarge:         return "type/title-large"
    case .title:              return "type/title"
    case .bodyEmphasized:     return "type/body-emphasized"
    case .body:               return "type/body"
    case .bodySecondary:      return "type/body-secondary"
    case .callout:            return "type/callout"
    case .caption:            return "type/caption"
    case .captionEmphasized:  return "type/caption-emphasized"
    case .sectionLabel:       return "type/section-label"
    case .tabLabel:           return "type/tab-label"
    }
}

private func sample(for style: BRTextStyle) -> String {
    switch style {
    case .logo:              return "BeYourself."
    case .titleLarge:        return "Title Large"
    case .title:             return "Réglages"
    case .bodyEmphasized:    return "Body Emphasized"
    case .body:              return "Body 17pt regular"
    case .bodySecondary:     return "Body Secondary"
    case .callout:           return "Callout"
    case .caption:           return "Il y a 8 h"
    case .captionEmphasized: return "2,4 k abonnés"
    case .sectionLabel:      return "Fonctionnalités"
    case .tabLabel:          return "Accueil"
    }
}
