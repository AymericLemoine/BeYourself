import SwiftUI
import Models

#Preview("Empty selection") {
    Color.brBgPrimary
        .ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            BRVibePickerSheet(
                selected: nil,
                onSelect: { _ in },
                onClear: nil
            )
        }
        .preferredColorScheme(.dark)
}

#Preview("Chill selected") {
    Color.brBgPrimary
        .ignoresSafeArea()
        .sheet(isPresented: .constant(true)) {
            BRVibePickerSheet(
                selected: .chill,
                onSelect: { _ in },
                onClear: {}
            )
        }
        .preferredColorScheme(.dark)
}
