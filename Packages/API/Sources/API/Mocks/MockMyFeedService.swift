import Foundation
import Combine
import Models

/// Mock impl. Seeds state from `me.json` on init and holds it in memory
/// for the app's lifetime. No persistence — every app launch resets to the
/// JSON seed, which is the intended behavior per the case-study scope.
///
/// State mutations are funneled through `publish(_:)` — the single writer.
/// Snapshots flow out through a `CurrentValueSubject` so any number of view
/// models can subscribe.
@MainActor
public final class MockMyFeedService: MyFeedService {

    // `subject` is a Combine `CurrentValueSubject` which is itself
    // thread-safe — its internal queue handles concurrent reads / writes.
    // Marking it `nonisolated let` lets `feedPublisher` (also nonisolated)
    // hand back the publisher without bouncing onto the main actor.
    nonisolated private let subject: CurrentValueSubject<MyFeed, Never>
    private let publishLatency: Duration

    public init(
        seedFileName: String = "me.json",
        publishLatency: Duration = .milliseconds(250)
    ) {
        let seed: MyFeed = (try? Bundle.module.decode(seedFileName)) ?? MockMyFeedService.empty
        self.subject = CurrentValueSubject(seed)
        self.publishLatency = publishLatency
    }

    public func fetchMe() async throws -> MyFeed {
        self.subject.value
    }

    public func publish(_ draft: BeYourselfDraft) async throws -> MyBeYourself {
        try await Task.sleep(for: self.publishLatency)

        let now = Date()
        let new = MyBeYourself(
            id: "mine-\(Int(now.timeIntervalSince1970))",
            photoUrl: draft.photoUrl,
            pipUrl: draft.pipUrl,
            postedAt: now,
            vibeId: draft.vibe?.rawValue,
            audience: draft.audience
        )

        var snapshot = self.subject.value
        // Newest-first ordering, matches our seed JSON.
        snapshot.beyourselfs.insert(new, at: 0)
        self.subject.send(snapshot)

        return new
    }

    nonisolated public var feedPublisher: AnyPublisher<MyFeed, Never> {
        self.subject.eraseToAnyPublisher()
    }

    // Fallback used only if `me.json` decoding ever fails (defensive — the
    // seed file ships in the bundle, so this branch shouldn't fire).
    private static let empty: MyFeed = MyFeed(
        user: User(
            id: "user-anonymous",
            username: "anonymous",
            isVerified: false,
            avatar: Avatar(initial: "?", palette: .userGreen)
        ),
        beyourselfs: []
    )
}
