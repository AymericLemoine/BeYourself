import Foundation
import Models

/// State variants for `BRPostFeed` — mirrors the Figma `Post BeYourself` set
/// (node 102:135) which exposes `state` × `vibe` properties.
public enum BRPostFeedState: Equatable, Sendable {
    /// Standard feed post — header + photo + PIP + realmojis bar + comments.
    case `default`
    /// Same as `.default` + a `VibePill` anchored top-right of the photo.
    case withVibe(Vibe)
    /// Minimalist post — header + photo + PIP only. No realmojis, no comments,
    /// no vibe pill.
    case clean

    /// `true` when the realmojis overlay should be rendered on the photo.
    public var showsRealmojis: Bool {
        self != .clean
    }

    /// `true` when the comments footer should be rendered below the photo.
    public var showsComments: Bool {
        self != .clean
    }

    /// The vibe to render in the top-right pill, if any.
    public var vibe: Vibe? {
        if case .withVibe(let v) = self { return v }
        return nil
    }
}
