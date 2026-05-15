import SwiftUI

private let photoGradient = LinearGradient(
    colors: [Color(red: 0.55, green: 0.5, blue: 0.45),
             Color(red: 0.18, green: 0.16, blue: 0.14)],
    startPoint: .topLeading, endPoint: .bottomTrailing
)
private let pipGradient = LinearGradient(
    colors: [Color(red: 0.10, green: 0.10, blue: 0.10),
             Color(red: 0.30, green: 0.26, blue: 0.24)],
    startPoint: .top, endPoint: .bottom
)

#Preview("Photo + PIP") {
    BRPostPhoto(photo: { photoGradient }, pip: { pipGradient })
        .padding(BRSpacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brBgPrimary)
        .preferredColorScheme(.dark)
}

#Preview("With caller overlay (vibe)") {
    BRPostPhoto(photo: { photoGradient }, pip: { pipGradient })
        .overlay(alignment: .topTrailing) {
            BRVibePill(vibe: .chill) {}
                .padding(12)
        }
        .padding(BRSpacing.md)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brBgPrimary)
        .preferredColorScheme(.dark)
}
