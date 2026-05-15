import Foundation
import Models

/// Loads the home-feed posts. The app target wires up `MockPostService`;
/// real network impl would conform to the same protocol later.
public protocol PostService: Sendable {
    /// Returns the current friends-feed (newest first).
    func fetchFeed() async throws -> [Post]
}
