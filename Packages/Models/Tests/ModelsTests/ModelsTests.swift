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

    // MARK: - VibeRoom multi-BeYourselfs

    func test_vibeRoom_members_collapsesMultipleBerealsFromSameUser_andOrdersByLatest() {
        let marieOld = Self.makeBeYourself(id: "1", userId: "marie", at: -3600 * 5)
        let marieMid = Self.makeBeYourself(id: "2", userId: "marie", at: -3600 * 2)
        let marieNew = Self.makeBeYourself(id: "3", userId: "marie", at: -60)
        let lucas    = Self.makeBeYourself(id: "4", userId: "lucas", at: -3600 * 4)
        let thomas   = Self.makeBeYourself(id: "5", userId: "thomas", at: -3600)

        let room = VibeRoom(vibe: .chill, beyourselfs: [marieOld, lucas, marieNew, thomas, marieMid])

        // 3 distinct friends, ordered by their most recent contribution desc.
        XCTAssertEqual(room.members.map(\.user.id), ["marie", "thomas", "lucas"])
        XCTAssertEqual(room.participants.count, 3)

        // Marie's slot carries all 3 of her beyourselfs, sorted ascending, with
        // additionalCount = 2 and `latest` being the most recent.
        let marie = room.members[0]
        XCTAssertEqual(marie.beyourselfs.map(\.id), ["1", "2", "3"])
        XCTAssertEqual(marie.additionalCount, 2)
        XCTAssertEqual(marie.latest.id, "3")
    }

    func test_vibeRoom_rooms_thresholdCountsDistinctUsers() {
        // 2 distinct users (marie ×3 + lucas ×1) — below threshold of 3.
        let beyourselfs = [
            Self.makeBeYourself(id: "1", userId: "marie", at: -10),
            Self.makeBeYourself(id: "2", userId: "marie", at: -20),
            Self.makeBeYourself(id: "3", userId: "marie", at: -30),
            Self.makeBeYourself(id: "4", userId: "lucas", at: -40)
        ]
        XCTAssertTrue(VibeRoom.rooms(from: beyourselfs).isEmpty)
    }

    private static func makeBeYourself(id: String, userId: String, at offset: TimeInterval) -> FriendBeYourself {
        FriendBeYourself(
            id: id,
            user: User(
                id: userId,
                username: userId,
                isVerified: false,
                avatar: Avatar(initial: String(userId.prefix(1)), palette: .red)
            ),
            vibeId: "chill",
            postedAt: Date(timeIntervalSinceNow: offset),
            photoUrl: URL(string: "https://example.com/photo.jpg")!,
            pipUrl:   URL(string: "https://example.com/pip.jpg")!
        )
    }
}
