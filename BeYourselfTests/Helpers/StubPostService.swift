import Foundation
import Combine
import API
import Models

// MARK: - PostService

/// Stub for `PostService` — returns a canned result. `@unchecked Sendable`
/// is fine for test doubles where thread safety isn't part of what's being
/// verified.
final class StubPostService: PostService, @unchecked Sendable {
    var result: Result<[Post], Error> = .success([])
    private(set) var fetchCount = 0

    func fetchFeed() async throws -> [Post] {
        self.fetchCount += 1
        switch self.result {
        case .success(let posts): return posts
        case .failure(let error): throw error
        }
    }
}

// MARK: - VibeRoomsService

final class StubVibeRoomsService: VibeRoomsService, @unchecked Sendable {
    var result: Result<[VibeRoom], Error> = .success([])
    private(set) var fetchCount = 0

    func fetchActiveRooms() async throws -> [VibeRoom] {
        self.fetchCount += 1
        switch self.result {
        case .success(let rooms): return rooms
        case .failure(let error): throw error
        }
    }
}

// MARK: - CareModeService

final class StubCareModeService: CareModeService, @unchecked Sendable {
    var result: Result<CareModeSignal, Error> = .success(CareModeSignal())
    private(set) var fetchCount = 0

    func fetchCareModeSignal() async throws -> CareModeSignal {
        self.fetchCount += 1
        switch self.result {
        case .success(let signal): return signal
        case .failure(let error): throw error
        }
    }
}

// MARK: - MyFeedService

/// Stub for `MyFeedService` — exposes a controllable `CurrentValueSubject`
/// so tests can drive the `feedPublisher` pipeline (Combine subscription
/// in `FeedViewModel.bindMyFeed`).
final class StubMyFeedService: MyFeedService, @unchecked Sendable {
    nonisolated private let subject: CurrentValueSubject<MyFeed, Never>

    /// Result returned by `publish(_:)`. Defaults to a failure so tests
    /// must explicitly opt-in to a successful publish path.
    var publishResult: Result<MyBeYourself, Error> = .failure(FeatureTestHelper.TestError.boom)
    private(set) var publishedDrafts: [BeYourselfDraft] = []

    init(seed: MyFeed) {
        self.subject = CurrentValueSubject(seed)
    }

    func fetchMe() async throws -> MyFeed { self.subject.value }

    func publish(_ draft: BeYourselfDraft) async throws -> MyBeYourself {
        self.publishedDrafts.append(draft)
        switch self.publishResult {
        case .success(let me): return me
        case .failure(let error): throw error
        }
    }

    nonisolated var feedPublisher: AnyPublisher<MyFeed, Never> {
        self.subject.eraseToAnyPublisher()
    }

    /// Push a new value through `feedPublisher` (used by tests that drive
    /// the `hasPostedToday` Combine pipeline).
    func emit(_ feed: MyFeed) { self.subject.send(feed) }
}

// MARK: - ChatService

final class StubChatService: ChatService, @unchecked Sendable {
    var fetchResult: Result<[ChatMessage], Error> = .success([])
    private(set) var fetchCalls: [String] = []
    private(set) var sentTexts: [(body: String, to: String)] = []
    private(set) var sentStickers: [(body: String, to: String)] = []

    /// Message returned by the next `sendText` / `sendSticker` call.
    /// Defaults to a generic stub; tests override per scenario.
    var nextMessage: ChatMessage = FeatureTestHelper.textMessage(id: "stub", isFromMe: true, body: "")

    func fetchMessages(with friendUserId: String) async throws -> [ChatMessage] {
        self.fetchCalls.append(friendUserId)
        switch self.fetchResult {
        case .success(let msgs): return msgs
        case .failure(let error): throw error
        }
    }

    func sendText(_ body: String, to friendUserId: String) async throws -> ChatMessage {
        self.sentTexts.append((body, friendUserId))
        return self.nextMessage
    }

    func sendSticker(_ emoji: String, to friendUserId: String) async throws -> ChatMessage {
        self.sentStickers.append((emoji, friendUserId))
        return self.nextMessage
    }
}
