import SwiftUI
import Models

private struct InputBarHost: View {
    @State var text: String = ""
    @State var isStickerActive: Bool = true
    let vibe: Vibe

    var body: some View {
        VStack {
            Spacer()
            BRChatInputBar(
                text: self.$text,
                vibe: self.vibe,
                isStickerActive: self.isStickerActive,
                onCamera: {},
                onToggleStickers: { self.isStickerActive.toggle() },
                onMicHold: {},
                onSend: { self.text = "" }
            )
        }
        .background(Color.brBgPrimary)
        .preferredColorScheme(.dark)
    }
}

#Preview("Chill")      { InputBarHost(vibe: .chill) }
#Preview("Mélancolie") { InputBarHost(vibe: .melancolie) }
