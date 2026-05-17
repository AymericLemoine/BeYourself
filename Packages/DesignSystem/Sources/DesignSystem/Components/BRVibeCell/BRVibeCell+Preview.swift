import SwiftUI
import Models

#Preview("All vibes — default") {
    ScrollView {
        VStack(spacing: 1) {
            ForEach(Array(Vibe.allCases.enumerated()), id: \.element) { index, vibe in
                BRVibeCell(
                    vibe: vibe,
                    isSelected: false,
                    position: positionFor(index, total: Vibe.allCases.count)
                ) {}
            }
        }
        .padding(BRSpacing.md)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(Color.brBgSurface)
    .preferredColorScheme(.dark)
}

#Preview("Picker — Chill selected") {
    BRVibePickerPreviewWrapper(initial: .chill)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.brBgSurface)
        .preferredColorScheme(.dark)
}

// MARK: - Stateful preview wrapper so the picker actually toggles selection

private struct BRVibePickerPreviewWrapper: View {
    @State var selected: Vibe

    init(initial: Vibe) {
        self._selected = State(initialValue: initial)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 1) {
                ForEach(Array(Vibe.allCases.enumerated()), id: \.element) { index, vibe in
                    BRVibeCell(
                        vibe: vibe,
                        isSelected: selected == vibe,
                        position: positionFor(index, total: Vibe.allCases.count)
                    ) {
                        selected = vibe
                    }
                }
            }
            .padding(BRSpacing.md)
        }
    }
}

private func positionFor(_ index: Int, total: Int) -> BRVibeCellPosition {
    if total == 1 { return .standalone }
    if index == 0 { return .first }
    if index == total - 1 { return .last }
    return .middle
}
