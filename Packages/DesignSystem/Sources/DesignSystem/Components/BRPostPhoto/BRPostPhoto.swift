import SwiftUI

/// The atomic BeYourself photo block — main photo + selfie PIP (top-left).
///
/// Renders at 3:4 aspect ratio with `BRRadius.xl` corners and a white-bordered
/// 120×160 PIP inset 12pt from the top-leading edge. Nothing else.
///
/// Use it standalone when you only need the photo, or compose it inside
/// `BRPostFeed` to get the full post layout (header, vibe pill, RealMojis,
/// comments). Overlays on top of the photo are the responsibility of the
/// caller — typically via `.overlay(alignment:)`.
///
/// ```swift
/// // Standalone
/// BRPostPhoto(photo: { gradient }, pip: { selfie })
///
/// // Adding an overlay yourself
/// BRPostPhoto(photo: { ... }, pip: { ... })
///     .overlay(alignment: .topTrailing) {
///         BRVibePill(vibe: .chill) {}.padding(12)
///     }
/// ```
///
/// Photo + PIP are `@ViewBuilder` slots so the design system stays dep-free
/// of networking (consumer passes AsyncImage, Image, gradient, anything).
public struct BRPostPhoto<Photo: View, PIP: View>: View {
    private let photo: () -> Photo
    private let pip: () -> PIP

    public init(
        @ViewBuilder photo: @escaping () -> Photo,
        @ViewBuilder pip: @escaping () -> PIP
    ) {
        self.photo = photo
        self.pip = pip
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                self.photo()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: BRRadius.xl, style: .continuous))

                self.pipView
                    .padding(.top, 12)
                    .padding(.leading, 12)
            }
        }
        .aspectRatio(3.0 / 4.0, contentMode: .fit)
    }

    private var pipView: some View {
        self.pip()
            .frame(width: 120, height: 160)
            .clipShape(RoundedRectangle(cornerRadius: BRRadius.lg, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: BRRadius.lg, style: .continuous)
                    .strokeBorder(Color.brBorderPhotoFrame, lineWidth: 2)
            )
    }
}
