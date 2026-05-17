import SwiftUI
import DesignSystem

/// Friends tab — V1 placeholder. Dark canvas with the screen title centered.
struct FriendsView: View {
    var body: some View {
        ZStack {
            Color.brBgPrimary.ignoresSafeArea()
            Text("Friends")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
        }
    }
}
