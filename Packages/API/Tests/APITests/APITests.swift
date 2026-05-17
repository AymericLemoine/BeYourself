import XCTest
import Combine
@testable import API
import Models

final class APITests: XCTestCase {

    // MARK: - feed.json (MockPostService)

    func test_feedJSON_decodesAvatarURLAndRealmojiURLs() async throws {
        let service = MockPostService(latency: .zero)
        let posts = try await service.fetchFeed()

        // Feed has 2 friend posts (anyme is intentionally excluded so the
        // current user doesn't see their own post in the friends feed).
        XCTAssertEqual(posts.count, 2)

        let marie = posts[0]
        XCTAssertEqual(marie.user.username, "marie")
        XCTAssertTrue(marie.user.avatar.hasPhoto)
        XCTAssertEqual(marie.realmojiAvatars.count, 2)

        let thomas = posts[1]
        XCTAssertFalse(thomas.user.avatar.hasPhoto)
        XCTAssertEqual(thomas.user.avatar.initial, "T")
        XCTAssertEqual(thomas.user.avatar.palette, .blue)
        XCTAssertTrue(thomas.realmojiAvatars.isEmpty)
    }

    func test_feedJSON_handles_nilVibeId_andEmptyComments() async throws {
        let service = MockPostService(latency: .zero)
        let posts = try await service.fetchFeed()

        let thomas = posts[1]
        XCTAssertNil(thomas.vibeId)
        XCTAssertTrue(thomas.comments.isEmpty)
        XCTAssertEqual(thomas.commentsCount, 0)
    }

    // MARK: - me.json (MockMyFeedService)

    @MainActor
    func test_meJSON_decodes_andHistoryHasTwoBeYourselfs() async throws {
        let service = MockMyFeedService(publishLatency: .zero)
        let me = try await service.fetchMe()

        XCTAssertEqual(me.user.username, "anyme")
        XCTAssertEqual(me.beyourselfs.count, 2)
        XCTAssertEqual(me.beyourselfs.first?.vibeId, "focus")
        XCTAssertFalse(me.hasPostedToday()) // seed dates are old
    }

    @MainActor
    func test_publish_appendsBeYourselfAtFront_andStampsServerSideFields() async throws {
        let service = MockMyFeedService(publishLatency: .zero)
        let before = try await service.fetchMe()

        let draft = BeYourselfDraft(
            photoUrl: URL(string: "https://example.com/back.jpg")!,
            pipUrl:   URL(string: "https://example.com/front.jpg")!,
            vibe: .melancolie,
            audience: .everyone
        )
        let posted = try await service.publish(draft)

        XCTAssertEqual(posted.vibeId, "melancolie")
        XCTAssertEqual(posted.audience, .everyone)
        XCTAssertTrue(posted.id.hasPrefix("mine-"), "service should stamp a fresh id")

        let after = try await service.fetchMe()
        XCTAssertEqual(after.beyourselfs.count, before.beyourselfs.count + 1)
        XCTAssertEqual(after.beyourselfs.first?.id, posted.id, "newest BeYourself should be at index 0")
        XCTAssertTrue(after.hasPostedToday(), "publishing should flip hasPostedToday")
    }

    @MainActor
    func test_feedPublisher_emits_initialSeed_andLatestAfterPublish() async throws {
        let service = MockMyFeedService(publishLatency: .zero)
        var snapshots: [Int] = []
        let cancellable = service.feedPublisher
            .sink { feed in snapshots.append(feed.beyourselfs.count) }

        // Initial value emits immediately (CurrentValueSubject semantics).
        XCTAssertEqual(snapshots, [2])

        _ = try await service.publish(BeYourselfDraft(
            photoUrl: URL(string: "https://example.com/x.jpg")!,
            pipUrl:   URL(string: "https://example.com/y.jpg")!
        ))

        XCTAssertEqual(snapshots, [2, 3], "publisher should emit again after publish")
        _ = cancellable
    }

    // MARK: - friends_beyourselfs.json (MockVibeRoomsService)

    func test_friendsBeYourselfsJSON_decodesAndProducesThreeRooms_orderedByParticipants() async throws {
        let service = MockVibeRoomsService(latency: .zero)
        let rooms = try await service.fetchActiveRooms()

        // Today's data: 4 Evasion, 3 Hype, 3 Mélancolie → 3 rooms.
        XCTAssertEqual(rooms.count, 3)

        // Sorted by participants desc.  Evasion has 4, the other two are
        // tied at 3 (order between them is non-deterministic).
        XCTAssertEqual(rooms[0].vibe, .evasion)
        XCTAssertEqual(rooms[0].participants.count, 4)

        let tiedVibes = Set([rooms[1].vibe, rooms[2].vibe])
        XCTAssertEqual(tiedVibes, Set([.hype, .melancolie]))
        XCTAssertEqual(rooms[1].participants.count, 3)
        XCTAssertEqual(rooms[2].participants.count, 3)
    }

    func test_vibeRoomsService_marieRoom_collapsesHerThreeBeYourselfsIntoOneMember() async throws {
        let service = MockVibeRoomsService(latency: .zero)
        let rooms = try await service.fetchActiveRooms()
        let evasion = rooms.first { $0.vibe == .evasion }

        XCTAssertNotNil(evasion)
        let marie = evasion?.members.first { $0.user.username == "marie" }
        XCTAssertNotNil(marie, "marie should be in the Evasion room")
        XCTAssertEqual(marie?.beyourselfs.count, 3, "marie's 3 BeYourselfs should be grouped under one member")
        XCTAssertEqual(marie?.additionalCount, 2, "+2 multi-badge")
    }

    func test_vibeRoomsService_unreadByVibe_isAppliedToRoom() async throws {
        let service = MockVibeRoomsService(latency: .zero)
        let rooms = try await service.fetchActiveRooms()

        // Group chats start fresh — JSON ships all unread counts at 0.
        // (The signal exists so the badge can light up when a real backend
        // returns non-zero values; the case-study scope simply doesn't
        // pre-populate any.)
        for room in rooms {
            XCTAssertEqual(room.unreadMessageCount, 0, "vibe \(room.vibe)")
        }
    }

    // MARK: - care_mode.json (MockCareModeService)

    func test_careModeJSON_decodes_listsFriendsInPattern() async throws {
        let service = MockCareModeService(latency: .zero)
        let signal = try await service.fetchCareModeSignal()

        // Case study scope: 1 friend in pattern (ana, 3 days). The model
        // accepts any number of entries — the BRCareModeBanner has a
        // `.multi` variant ready for when more friends are in pattern.
        XCTAssertEqual(signal.friendsInPattern.count, 1)
        XCTAssertEqual(signal.friendsInPattern[0].user.username, "ana")
        XCTAssertEqual(signal.friendsInPattern[0].daysInPattern, 3)
    }

    func test_careModeService_missingFile_returnsEmptySignal() async throws {
        let service = MockCareModeService(latency: .zero, fileName: "does_not_exist.json")
        let signal = try await service.fetchCareModeSignal()
        XCTAssertTrue(signal.isEmpty)
    }

    // MARK: - chats.json (MockChatService)

    func test_chatsJSON_decodes_marieThread_inOrder() async throws {
        let service = MockChatService(latency: .zero)
        let thread = try await service.fetchMessages(with: "user-marie")

        XCTAssertEqual(thread.count, 5)
        XCTAssertEqual(thread[0].type, "system")
        XCTAssertEqual(thread[1].body, "Bro today's coffee was insane")
        XCTAssertTrue(thread[2].isFromMe)
        XCTAssertEqual(thread[3].type, "sticker")
    }

    func test_chatService_unknownFriend_returnsEmpty() async throws {
        let service = MockChatService(latency: .zero)
        let thread = try await service.fetchMessages(with: "user-unknown")
        XCTAssertEqual(thread, [], "unknown friend ids should resolve to an empty thread")
    }

    func test_chatService_sendText_roundTripsIntoSubsequentFetch() async throws {
        let service = MockChatService(latency: .zero)
        let before = try await service.fetchMessages(with: "user-marie")

        let sent = try await service.sendText("hey", to: "user-marie")
        XCTAssertEqual(sent.type, "text")
        XCTAssertEqual(sent.body, "hey")
        XCTAssertTrue(sent.isFromMe)

        let after = try await service.fetchMessages(with: "user-marie")
        XCTAssertEqual(after.count, before.count + 1)
        XCTAssertEqual(after.last?.id, sent.id)
    }

    func test_chatService_sendSticker_roundTrips() async throws {
        let service = MockChatService(latency: .zero)
        let sent = try await service.sendSticker("heart.fill", to: "user-ana")

        XCTAssertEqual(sent.type, "sticker")
        XCTAssertEqual(sent.body, "heart.fill")

        let after = try await service.fetchMessages(with: "user-ana")
        XCTAssertTrue(after.contains { $0.id == sent.id })
    }

    func test_chatService_sendIntoUnknownThread_createsThread() async throws {
        let service = MockChatService(latency: .zero)
        let sent = try await service.sendText("first one", to: "user-new")

        let after = try await service.fetchMessages(with: "user-new")
        XCTAssertEqual(after.map(\.id), [sent.id])
    }

    // MARK: - APIError

    func test_apiError_errorDescription_isFrenchAndUserFriendly() {
        XCTAssertEqual(APIError.notFound.errorDescription, "Fichier introuvable dans le bundle.")
        XCTAssertEqual(APIError.simulatedFailure.errorDescription, "Erreur simulée (mock).")
        XCTAssertEqual(APIError.decodingFailed("oops").errorDescription, "Échec de décodage : oops")
    }
}
