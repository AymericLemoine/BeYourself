import SwiftUI
import DesignSystem

/// Memories tab — V1 placeholder. Dark canvas with the screen title centered.
struct MemoriesView: View {
    var body: some View {
        ZStack {
            Color.brBgPrimary.ignoresSafeArea()
            Text("Memories")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
        }
    }
}
