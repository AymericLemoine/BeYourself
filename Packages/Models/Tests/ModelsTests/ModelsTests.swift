import XCTest
@testable import Models

final class ModelsTests: XCTestCase {
    func test_avatar_hasPhoto_whenURLPresent() {
        let sut = Avatar(url: URL(string: "https://example.com/a.jpg")!, initial: "A", palette: .red)
        XCTAssertTrue(sut.hasPhoto)
    }

    func test_avatar_hasPhoto_falseWhenURLNil() {
        let sut = Avatar(url: nil, initial: "T", palette: .blue)
        XCTAssertFalse(sut.hasPhoto)
    }

    func test_avatar_uppercasesInitial() {
        let sut = Avatar(initial: "z", palette: .green)
        XCTAssertEqual(sut.initial, "Z")
    }

    func test_post_fixture_decodesExpectedShape() {
        let sut = Post.fixture()
        XCTAssertEqual(sut.user.username, "anyme")
        XCTAssertEqual(sut.realmojiAvatars.count, 3)
        XCTAssertTrue(sut.user.avatar.hasPhoto)
    }
}
