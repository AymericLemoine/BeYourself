import SwiftUI
import Models

#Preview("All vibes") {
    ScrollView {
        VStack(spacing: 10) {
            ForEach(Vibe.allCases, id: \.self) { vibe in
                BRVibeRoomBanner(vibe: vibe) {}
            }
        }
        .padding(BRSpacing.md)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Chill — alone on canvas") {
    VStack {
        BRVibeRoomBanner(vibe: .chill) {}
            .padding(.horizontal, 14)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    .padding(.top, 80)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
