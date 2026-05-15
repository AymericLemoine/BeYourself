import Foundation
import Models

/// Reads the feed from `Resources/MockData/feed.json` shipped inside the API
/// bundle. Simulates network latency via `Task.sleep` so the UI can show its
/// loading state at least briefly.
public final class MockPostService: PostService {
    private let latency: Duration
    private let fileName: String

    public init(latency: Duration = .milliseconds(300), fileName: String = "feed.json") {
        self.latency = latency
        self.fileName = fileName
    }

    public func fetchFeed() async throws -> [Post] {
        try await Task.sleep(for: self.latency)
        let payload: FeedPayload = try Bundle.module.decode(self.fileName)
        return payload.posts
    }
}

private struct FeedPayload: Decodable {
    let posts: [Post]
}
