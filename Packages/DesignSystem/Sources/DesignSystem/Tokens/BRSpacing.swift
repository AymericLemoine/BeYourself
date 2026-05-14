import CoreGraphics

// Spacing tokens — base 4 (§4.1 of design-system.md).
public enum BRSpacing {
    /// `4pt` — tight gap between icon and adjacent text.
    public static let xxs: CGFloat = 4
    /// `8pt` — compact internal padding.
    public static let xs:  CGFloat = 8
    /// `12pt` — round-button padding, tight element gaps.
    public static let sm:  CGFloat = 12
    /// `16pt` — screen horizontal margin, card internal padding.
    public static let md:  CGFloat = 16
    /// `24pt` — gap between sections in a single list.
    public static let lg:  CGFloat = 24
    /// `32pt` — gap between major groups (header → content).
    public static let xl:  CGFloat = 32
    /// `48pt` — generous, airy spacing ("Trouver plus d'amis" zone).
    public static let xxl: CGFloat = 48
}
