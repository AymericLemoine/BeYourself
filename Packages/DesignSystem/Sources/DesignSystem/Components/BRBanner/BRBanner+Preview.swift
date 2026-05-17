import SwiftUI

#Preview("Variants") {
    VStack(spacing: BRSpacing.md) {
        BRBanner(variant: .alert) {}
        BRBanner(variant: .vibeAnnouncement) {}
    }
    .padding(BRSpacing.md)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Custom message") {
    VStack(spacing: BRSpacing.md) {
        BRBanner(variant: .alert, message: "Tu rates 3 BeYourselfs par semaine sans notifs.") {}
        BRBanner(variant: .vibeAnnouncement, message: "Marie a tagué Chill. Rejoins le mood.") {}
    }
    .padding(BRSpacing.md)
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
