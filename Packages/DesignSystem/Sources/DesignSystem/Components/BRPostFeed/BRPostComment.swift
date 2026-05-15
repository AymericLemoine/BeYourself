import Foundation

/// One comment preview line under a `BRPostFeed`. Bold username + space +
/// regular text, all in `Color.brTextPrimary`.
public struct BRPostComment: Hashable, Identifiable, Sendable {
    public let id = UUID()
    public let username: String
    public let text: String

    public init(username: String, text: String) {
        self.username = username
        self.text = text
    }
}
