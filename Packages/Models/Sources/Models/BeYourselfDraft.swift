import Foundation

/// Write-only payload submitted to `MyFeedService.publish(_:)`. Carries
/// everything the publish screen has composed — `id` and `postedAt` are
/// stamped by the service when the BeYourself is created.
public struct BeYourselfDraft: Hashable, Sendable {
    public let photoUrl: URL
    public let pipUrl: URL
    public let vibe: Vibe?
    public let audience: Audience

    public init(
        photoUrl: URL,
        pipUrl: URL,
        vibe: Vibe? = nil,
        audience: Audience = .friends
    ) {
        self.photoUrl = photoUrl
        self.pipUrl = pipUrl
        self.vibe = vibe
        self.audience = audience
    }
}
