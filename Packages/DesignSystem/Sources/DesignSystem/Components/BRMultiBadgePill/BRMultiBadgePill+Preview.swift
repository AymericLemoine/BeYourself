import SwiftUI

#Preview("Variants") {
    VStack(spacing: 12) {
        BRMultiBadgePill(count: 1)
        BRMultiBadgePill(count: 2)
        BRMultiBadgePill(count: 3)
        BRMultiBadgePill(count: 4)
        BRMultiBadgePill(count: 9) // capped to +4
    }
    .padding()
    .background(Color.purple.gradient)
    .preferredColorScheme(.dark)
}
