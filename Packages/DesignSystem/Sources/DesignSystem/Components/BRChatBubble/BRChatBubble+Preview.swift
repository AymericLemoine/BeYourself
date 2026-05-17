import SwiftUI
import Models

#Preview("Bubbles") {
    VStack(alignment: .leading, spacing: 10) {
        BRChatBubble(kind: .system("11:32"), side: .received, vibeColor: Vibe.chill.color)
        BRChatBubble(kind: .text("Bro le café d'aujourd'hui était insane"), side: .received, vibeColor: Vibe.chill.color)
        BRChatBubble(kind: .text("Trop, et tu es chez qui là ?"), side: .sent, vibeColor: Vibe.chill.color)
        BRChatBubble(kind: .sticker("☕"), side: .received, vibeColor: Vibe.chill.color)
        BRChatBubble(kind: .text("aha énormeee 😂"), side: .sent, vibeColor: Vibe.chill.color)
    }
    .padding(14)
    .frame(maxWidth: .infinity)
    .background(Color.brBgPrimary)
    .preferredColorScheme(.dark)
}
