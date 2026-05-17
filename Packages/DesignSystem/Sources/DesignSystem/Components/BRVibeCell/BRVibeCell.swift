import SwiftUI
import Models

/// Picker row representing one vibe — matches the Figma `VibeCell` set
/// (node 156:416, 16 variants = 8 vibes × {default, selected}).
///
/// Layout: `[Swatch 28pt with icon] [Title 15pt + Subtitle 12pt] [Radio 22pt]`
/// on a `brBgSurfaceElevated` row, height 64pt, padding 16h / 14v.
public struct BRVibeCell: View {
    private let vibe: Vibe
    private let isSelected: Bool
    private let position: BRVibeCellPosition
    private let action: () -> Void

    public init(
        vibe: Vibe,
        isSelected: Bool,
        position: BRVibeCellPosition = .standalone,
        action: @escaping () -> Void
    ) {
        self.vibe = vibe
        self.isSelected = isSelected
        self.position = position
        self.action = action
    }

    public var body: some View {
        Button(action: self.action) {
            HStack(spacing: BRSpacing.md) {
                self.circleIcon
                VStack(alignment: .leading, spacing: 2) {
                    Text(self.vibe.displayName)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(Color.brTextPrimary)
                    Text(self.vibe.subtitle)
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(Color.brTextSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                self.radio
            }
            .padding(.horizontal, BRSpacing.md)
            .padding(.vertical, BRSpacing.md)
            .frame(minHeight: 64)
            .background(self.background)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Circle icon
    
    private var circleIcon: some View {
        ZStack {
            Circle()
                .fill(self.vibe.color.opacity(self.vibe.swatchOpacity))
            BRVibeIcon(self.vibe, size: 16)
        }
        .frame(width: 28, height: 28)
    }

    // MARK: - Radio
    
    @ViewBuilder
    private var radio: some View {
        if self.isSelected {
            ZStack {
                Circle().fill(Color.brTextPrimary)
                Text("✓")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.brTextInverse)
            }
            .frame(width: 22, height: 22)
        } else {
            Circle()
                .strokeBorder(Color(hex: 0x5C5C5E), lineWidth: 1.5)
                .frame(width: 22, height: 22)
        }
    }

    // MARK: - Background with per-position corners
    
    private var background: some View {
        let (topLeadingRadius,
             topTrailingRadius,
             bottomLeadingRadius,
             bottomTrailingRadius) = self.position.corners
        return UnevenRoundedRectangle(
            topLeadingRadius: topLeadingRadius,
            bottomLeadingRadius: bottomLeadingRadius,
            bottomTrailingRadius: bottomTrailingRadius,
            topTrailingRadius: topTrailingRadius,
            style: .continuous
        )
        .fill(Color.brBgSurfaceElevated)
    }
}
