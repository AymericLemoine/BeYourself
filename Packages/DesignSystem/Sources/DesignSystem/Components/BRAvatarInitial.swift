import SwiftUI

/// Lightweight data type for the small "initial + color" avatars used inside
/// `BRMiniAvatarStack` (Vibe Pulse cards, Vibe Room headers, etc.).
public struct BRAvatarInitial: Hashable, Sendable {
    public let initial: String
    public let color: Color

    public init(initial: String, color: Color) {
        self.initial = String(initial.prefix(1)).uppercased()
        self.color = color
    }
}
