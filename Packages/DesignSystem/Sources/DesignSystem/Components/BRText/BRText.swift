import SwiftUI

/// Renders text using a `BRTextStyle` token.
///
/// Applies font, weight, line height (via `lineSpacing`), tracking, case rule, and color
/// in one place — feature views should never reach past this component to set typography.
public struct BRText: View {
    private let text: String
    private let style: BRTextStyle
    private let color: Color

    public init(_ text: String, style: BRTextStyle, color: Color = .brTextPrimary) {
        self.text = text
        self.style = style
        self.color = color
    }

    public var body: some View {
        Text(self.text)
            .font(self.style.font)
            .tracking(self.style.tracking)
            .lineSpacing(max(0, self.style.lineHeight - self.style.size))
            .textCase(self.style.isUppercase ? .uppercase : nil)
            .foregroundStyle(self.color)
    }
}
