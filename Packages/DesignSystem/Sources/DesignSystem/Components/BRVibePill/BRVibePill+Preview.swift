import SwiftUI
import Models

#Preview("All variants") {
    VStack(alignment: .leading, spacing: BRSpacing.sm) {
        BRVibePill(vibe: nil) {}
        ForEach(Vibe.allCases, id: \.self) { vibe in
            BRVibePill(vibe: vibe) {}
        }
    }
    .padding(BRSpacing.lg)
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}

#Preview("Interactive — tap to cycle") {
    BRVibePillPreviewWrapper()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brBgPrimary)
        .preferredColorScheme(.dark)
}

private struct BRVibePillPreviewWrapper: View {
    @State private var index: Int = -1   // -1 = empty, 0..7 = vibe

    var current: Vibe? {
        index < 0 ? nil : Vibe.allCases[index]
    }

    var body: some View {
        VStack(spacing: BRSpacing.md) {
            BRVibePill(vibe: current) {
                index = (index + 1) % (Vibe.allCases.count + 1) - 1
                if index < -1 { index = -1 }
            }
            Text("Tap to cycle: empty → 8 vibes → empty")
                .font(.system(size: 13))
                .foregroundStyle(Color.brTextSecondary)
        }
    }
}
