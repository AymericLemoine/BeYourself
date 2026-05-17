import XCTest
import Combine
@testable import BeYourself
import API
import Models
import DesignSystem

@MainActor
final class FeedViewModelTests: XCTestCase {

    // MARK: - Fixtures

    private var posts: StubPostService!
    private var myFeed: StubMyFeedService!
    private var rooms: StubVibeRoomsService!
    private var care: StubCareModeService!

    override func setUp() {
        super.setUp()
        self.posts = StubPostService()
        self.myFeed = StubMyFeedService(seed: FeatureTestHelper.myFeed(hasPostedToday: false))
        self.rooms = StubVibeRoomsService()
        self.care = StubCareModeService()
    }

    private func makeSUT(
        onOpenPost: @escaping (Post) -> Void = { _ in },
        onTapPublishCTA: @escaping () -> Void = {},
        onOpenRoom: @escaping (VibeRoom) -> Void = { _ in },
        onOpenCareModeChat: @escaping (User) -> Void = { _ in }
    ) -> FeedViewModel {
        FeedViewModel(
            postService: self.posts,
            myFeedService: self.myFeed,
            vibeRoomsService: self.rooms,
            careModeService: self.care,
            onOpenPost: onOpenPost,
            onTapPublishCTA: onTapPublishCTA,
            onOpenRoom: onOpenRoom,
            onOpenCareModeChat: onOpenCareModeChat
        )
    }

    // MARK: - load()

    func test_load_setsLoadedState_whenServiceReturnsPosts() async {
        self.posts.result = .success([FeatureTestHelper.post(id: "a"), FeatureTestHelper.post(id: "b")])
        let sut = self.makeSUT()

        await sut.load()

        guard case .loaded(let rows) = sut.state else {
            return XCTFail("expected .loaded, got \(sut.state)")
        }
        XCTAssertEqual(rows.map(\.id), ["a", "b"])
        XCTAssertEqual(self.posts.fetchCount, 1)
    }

    func test_load_setsEmptyState_whenServiceReturnsNoPosts() async {
        self.posts.result = .success([])
        let sut = self.makeSUT()

        await sut.load()

        XCTAssertEqual(sut.state, .empty)
    }

    func test_load_setsErrorState_whenPostServiceThrows() async {
        self.posts.result = .failure(FeatureTestHelper.TestError.boom)
        let sut = self.makeSUT()

        await sut.load()

        guard case .error(let msg) = sut.state else {
            return XCTFail("expected .error, got \(sut.state)")
        }
        XCTAssertFalse(msg.isEmpty)
    }

    func test_load_populatesVibeRooms_fromService() async {
        self.posts.result = .success([FeatureTestHelper.post()])
        self.rooms.result = .success([FeatureTestHelper.room(vibe: .evasion, friends: 4)])
        let sut = self.makeSUT()

        await sut.load()

        XCTAssertEqual(sut.vibeRooms.count, 1)
        XCTAssertEqual(sut.vibeRooms.first?.vibe, .evasion)
        XCTAssertEqual(sut.vibeRooms.first?.totalFriends, 4)
    }

    func test_load_populatesCareModePatterns_fromService() async {
        self.posts.result = .success([FeatureTestHelper.post()])
        self.care.result = .success(CareModeSignal(friendsInPattern: [
            FeatureTestHelper.friendInPattern(FeatureTestHelper.alice, days: 3)
        ]))
        let sut = self.makeSUT()

        await sut.load()

        XCTAssertEqual(sut.careModePatterns.count, 1)
        XCTAssertEqual(sut.careModePatterns.first?.user.id, "user-alice")
        XCTAssertEqual(sut.careModePatterns.first?.daysInPattern, 3)
    }

    func test_load_isForgiving_whenOnlyCareModeServiceThrows() async {
        // Care Mode is treated as a soft signal: when it errors, the feed
        // still loads, the banner just stays hidden.
        self.posts.result = .success([FeatureTestHelper.post()])
        self.care.result = .failure(FeatureTestHelper.TestError.boom)
        let sut = self.makeSUT()

        await sut.load()

        if case .error = sut.state {
            XCTFail("Care Mode failure should not bubble up to feed state")
        }
        XCTAssertTrue(sut.careModePatterns.isEmpty)
    }

    // MARK: - hasPostedToday (Combine pipeline)

    func test_hasPostedToday_followsMyFeedPublisher() async {
        let sut = self.makeSUT()
        await Task.yield() // let the initial CurrentValueSubject value flow

        XCTAssertFalse(sut.hasPostedToday)

        self.myFeed.emit(FeatureTestHelper.myFeed(hasPostedToday: true))

        // Pipeline dispatches onto main; give it a beat to land.
        let exp = self.expectation(description: "hasPostedToday flips")
        var observer: AnyCancellable?
        observer = sut.$hasPostedToday
            .dropFirst()
            .sink { value in
                if value { exp.fulfill() }
            }
        await self.fulfillment(of: [exp], timeout: 1.0)
        _ = observer
    }

    // MARK: - Callbacks

    func test_tapPublishCTA_invokesCallback() async {
        var called = false
        let sut = self.makeSUT(onTapPublishCTA: { called = true })

        sut.tapPublishCTA()

        XCTAssertTrue(called)
    }

    func test_openPost_invokesCallback_withUnderlyingPost() async {
        let post = FeatureTestHelper.post(id: "p-123")
        var opened: Post?
        let sut = self.makeSUT(onOpenPost: { opened = $0 })
        self.posts.result = .success([post])
        await sut.load()

        guard case .loaded(let rows) = sut.state, let first = rows.first else {
            return XCTFail("load failed")
        }
        sut.openPost(first)

        XCTAssertEqual(opened?.id, "p-123")
    }

    func test_openRoom_resolvesAndInvokesCallback() async {
        let room = FeatureTestHelper.room(vibe: .hype)
        self.posts.result = .success([FeatureTestHelper.post()])
        self.rooms.result = .success([room])
        var opened: VibeRoom?
        let sut = self.makeSUT(onOpenRoom: { opened = $0 })
        await sut.load()

        sut.openRoom(sut.vibeRooms[0])

        XCTAssertEqual(opened?.vibe, .hype)
    }

    func test_tapCareModeBanner_invokesCallback_withFirstFriend() async {
        let user = FeatureTestHelper.bob
        self.posts.result = .success([FeatureTestHelper.post()])
        self.care.result = .success(CareModeSignal(friendsInPattern: [
            FeatureTestHelper.friendInPattern(user, days: 2)
        ]))
        var opened: User?
        let sut = self.makeSUT(onOpenCareModeChat: { opened = $0 })
        await sut.load()

        sut.tapCareModeBanner()

        XCTAssertEqual(opened?.id, "user-bob")
    }

    func test_tapCareModeBanner_doesNothing_whenNoFriendInPattern() async {
        self.posts.result = .success([FeatureTestHelper.post()])
        var opened: User?
        let sut = self.makeSUT(onOpenCareModeChat: { opened = $0 })
        await sut.load()

        sut.tapCareModeBanner()

        XCTAssertNil(opened)
    }

    // MARK: - Pure helpers

    func test_commentBadge_returnsNil_forZero() async {
        let sut = self.makeSUT()
        XCTAssertNil(sut.commentBadge(for: 0))
    }

    func test_commentBadge_returnsRawCount_forOneToNine() async {
        let sut = self.makeSUT()
        XCTAssertEqual(sut.commentBadge(for: 1), "1")
        XCTAssertEqual(sut.commentBadge(for: 9), "9")
    }

    func test_commentBadge_clamps_toNinePlus_beyondNine() async {
        let sut = self.makeSUT()
        XCTAssertEqual(sut.commentBadge(for: 10), "9+")
        XCTAssertEqual(sut.commentBadge(for: 250), "9+")
    }

    func test_feedState_returnsWithVibe_whenVibeKnown() async {
        let sut = self.makeSUT()
        let state = sut.feedState(for: FeatureTestHelper.post(vibeId: "evasion"))
        if case .withVibe(let v) = state {
            XCTAssertEqual(v, .evasion)
        } else {
            XCTFail("expected .withVibe, got \(state)")
        }
    }

    func test_feedState_returnsDefault_whenVibeIdMissing() async {
        let sut = self.makeSUT()
        let state = sut.feedState(for: FeatureTestHelper.post(vibeId: nil))
        if case .default = state {} else { XCTFail("expected .default, got \(state)") }
    }

    func test_feedState_returnsDefault_whenVibeIdUnknown() async {
        let sut = self.makeSUT()
        let state = sut.feedState(for: FeatureTestHelper.post(vibeId: "not-a-vibe"))
        if case .default = state {} else { XCTFail("expected .default, got \(state)") }
    }
}
