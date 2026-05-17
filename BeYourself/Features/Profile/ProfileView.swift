import SwiftUI
import DesignSystem

/// Profile tab — V1 placeholder. Dark canvas with the screen title centered.
struct ProfileView: View {
    var body: some View {
        ZStack {
            Color.brBgPrimary.ignoresSafeArea()
            Text("Profile")
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Color.brTextPrimary)
        }
    }
}
