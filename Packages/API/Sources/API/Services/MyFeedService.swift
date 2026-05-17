import Foundation
import Combine
import Models

/// Reads + mutates *my own* BeReals. Separate from `PostService` (friends'
/// content) so the cache lifecycle, auth scopes, and pagination concerns
/// stay decoupled at scale.
public protocol MyFeedService {
    /// One-shot snapshot read. Useful for warming a screen.
    func fetchMe() async throws -> MyFeed

    /// Publish a new BeReal. Returns the server-stamped record.
    @discardableResult
    func publish(_ draft: BeRealDraft) async throws -> MyBeReal

    /// Continuous feed of snapshots. Emits the current value to new
    /// subscribers immediately (CurrentValueSubject semantics) so views can
    /// `assign` to it without an initial empty frame.
    var feedPublisher: AnyPublisher<MyFeed, Never> { get }
}
