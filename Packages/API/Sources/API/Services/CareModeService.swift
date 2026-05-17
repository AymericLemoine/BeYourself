import Foundation
import Models

/// Care Mode signal feed — lists the user's friends currently in Pattern
/// Mélancolie (see `spec-care-mode.md`). One fetch per home-feed load is
/// enough for V1; a real backend would push updates via a long-lived
/// subscription so the banner can appear/disappear in-session.
public protocol CareModeService: Sendable {
    /// Returns the current Care Mode signal. May be empty (no friends in
    /// pattern), in which case the home feed banner is hidden.
    func fetchCareModeSignal() async throws -> CareModeSignal
}
