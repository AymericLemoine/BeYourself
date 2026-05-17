import SwiftUI
import Models

/// Bottom sheet that lets the user pick (or clear) a vibe for their BeYourself.
/// Matches the Figma "Choisis une vibe" sheet (node 216:2617).
///
/// UX detail: when the user taps a cell, the selection is shown locally
/// (checkmark appears) for `confirmDelay` *before* the parent's
/// `onSelect` / `onClear` callback fires. That way the user gets a beat of
/// visual confirmation before the sheet dismisses.
public struct BRVibePickerSheet: View {

    public static let defaultConfirmDelay: Duration = .milliseconds(400)

    private let selected: Vibe?
    private let onSelect: (Vibe) -> Void
    private let onClear: (() -> Void)?
    private let confirmDelay: Duration

    /// Local view-state holds the *pending* selection (after tap, before the
    /// parent callback fires). This is what drives the checkmark visual.
    @State private var pendingSelection: Vibe?

    public init(
        selected: Vibe?,
        onSelect: @escaping (Vibe) -> Void,
        onClear: (() -> Void)? = nil,
        confirmDelay: Duration = BRVibePickerSheet.defaultConfirmDelay
    ) {
        self.selected = selected
        self.onSelect = onSelect
        self.onClear = onClear
        self.confirmDelay = confirmDelay
        self._pendingSelection = State(initialValue: selected)
    }

    public var body: some View {
        VStack(spacing: 0) {
            self.grabHandle
            self.title
            self.cellList
        }
        .background(Color.brBgSurface)
        .presentationDetents([.fraction(0.85)])
        .presentationDragIndicator(.hidden)
        .preferredColorScheme(.dark)
    }

    private var grabHandle: some View {
        Capsule(style: .continuous)
            .fill(Color.white.opacity(0.3))
            .frame(width: 36, height: 5)
            .padding(.top, BRSpacing.sm)
            .padding(.bottom, BRSpacing.md)
    }

    private var title: some View {
        Text("Pick a vibe")
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Color.brTextPrimary)
            .frame(maxWidth: .infinity)
            .padding(.bottom, BRSpacing.md)
    }

    private var cellList: some View {
        ScrollView {
            VStack(spacing: 1) {
                let cases = Vibe.allCases
                ForEach(Array(cases.enumerated()), id: \.element) { index, vibe in
                    BRVibeCell(
                        vibe: vibe,
                        isSelected: vibe == self.pendingSelection,
                        position: self.position(at: index, of: cases.count)
                    ) {
                        self.handleTap(on: vibe)
                    }
                }
            }
            .padding(.horizontal, BRSpacing.md)
            .padding(.bottom, BRSpacing.lg)
        }
    }

    private func handleTap(on vibe: Vibe) {
        // Animate the checkmark in immediately so the user sees their pick.
        withAnimation(.easeOut(duration: 0.15)) {
            self.pendingSelection = vibe
        }

        // Then forward to the parent after a beat — gives them time to
        // register the selection before the sheet dismisses.
        Task { @MainActor in
            try? await Task.sleep(for: self.confirmDelay)

            if self.pendingSelection == self.selected, let onClear = self.onClear {
                // Tapped the already-selected vibe → clear it.
                onClear()
            } else {
                self.onSelect(vibe)
            }
        }
    }

    private func position(at index: Int, of count: Int) -> BRVibeCellPosition {
        if count == 1 { return .standalone }
        if index == 0 { return .first }
        if index == count - 1 { return .last }
        return .middle
    }
}
