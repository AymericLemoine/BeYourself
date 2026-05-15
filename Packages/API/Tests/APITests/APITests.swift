import XCTest
@testable import API
import Models

final class APITests: XCTestCase {
    func test_feedJSON_decodesAvatarURLAndRealmojiURLs() async throws {
        let service = MockPostService(latency: .zero)
        let posts = try await service.fetchFeed()

        XCTAssertEqual(posts.count, 3)

        let first = posts[0]
        XCTAssertTrue(first.user.avatar.hasPhoto)
        XCTAssertEqual(first.realmojiAvatars.count, 3)

        let thomas = posts[2]
        XCTAssertFalse(thomas.user.avatar.hasPhoto)
        XCTAssertEqual(thomas.user.avatar.initial, "T")
        XCTAssertEqual(thomas.user.avatar.palette, .blue)
        XCTAssertTrue(thomas.realmojiAvatars.isEmpty)
    }
}
