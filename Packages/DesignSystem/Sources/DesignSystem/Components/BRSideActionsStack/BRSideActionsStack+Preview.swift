import SwiftUI

#Preview("Variants") {
    HStack(spacing: 40) {
        BRSideActionsStack()
        BRSideActionsStack(commentBadge: "9+")
        BRSideActionsStack(commentBadge: "3")
    }
    .padding(BRSpacing.lg)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Over a photo") {
    ZStack(alignment: .trailing) {
        LinearGradient(
            colors: [Color(red: 0.55, green: 0.5, blue: 0.45),
                     Color(red: 0.18, green: 0.16, blue: 0.14)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        .frame(width: 361, height: 481)
        .clipShape(RoundedRectangle(cornerRadius: BRRadius.xl, style: .continuous))

        BRSideActionsStack(commentBadge: "9+")
            .padding(.trailing, 8)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
