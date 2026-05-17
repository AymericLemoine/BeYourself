import Foundation
import Combine
import Models

/// Reads + mutates *my own* BeYourselfs. Separate from `PostService` (friends'
/// content) so the cache lifecycle, auth scopes, and pagination concerns
/// stay decoupled at scale.
public protocol MyFeedService {
    /// One-shot snapshot read. Useful for warming a screen.
    func fetchMe() async throws -> MyFeed

    /// Publish a new BeYourself. Returns the server-stamped record.
    @discardableResult
    func publish(_ draft: BeYourselfDraft) async throws -> MyBeYourself

    /// Continuous feed of snapshots. Emits the current value to new
    /// subscribers immediately (CurrentValueSubject semantics) so views can
    /// `assign` to it without an initial empty frame.
    var feedPublisher: AnyPublisher<MyFeed, Never> { get }
}
