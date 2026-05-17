import SwiftUI
import Models

#Preview("Variants") {
    HStack(spacing: 16) {
        BRVibeChatButton(vibe: .chill,      unreadCount: 0,  action: {})
        BRVibeChatButton(vibe: .melancolie, unreadCount: 3,  action: {})
        BRVibeChatButton(vibe: .hype,       unreadCount: 12, action: {})
    }
    .padding()
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
