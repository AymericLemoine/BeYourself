import Foundation

/// One comment line on a post — preview-grade (we don't store author IDs
/// because the mock backend doesn't need them for V1).
public struct Comment: Identifiable, Codable, Hashable, Sendable {
    public let id: UUID
    public let username: String
    public let text: String

    public init(id: UUID = UUID(), username: String, text: String) {
        self.id = id
        self.username = username
        self.text = text
    }
}
