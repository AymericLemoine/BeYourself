import CoreGraphics

// Corner-radius tokens (§5 of design-system.md).
public enum BRRadius {
    /// `8pt` — small PIP thumbnails (front camera in "Mes Amis").
    public static let sm:   CGFloat = 8
    /// `12pt` — post PIP (selfie over main photo).
    public static let md:   CGFloat = 12
    /// `16pt` — cards, list groups, search bar, banners.
    public static let lg:   CGFloat = 16
    /// `20pt` — main BeYourself photos, suggestion cards.
    public static let xl:   CGFloat = 20
    /// Fully rounded — primary/secondary buttons, tab bar, badges.
    public static let pill: CGFloat = 9999
}
