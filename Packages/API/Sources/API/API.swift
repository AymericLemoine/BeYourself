// API package — service protocols + mock implementations.
//
// Layering:
//   Service protocol (public)
//     └── Mock<Service> (public, decodes bundled JSON)
//
// Conventions:
// - One protocol per domain (PostService, FriendService, ...).
// - Mocks live in `Mocks/Mock<Domain>Service.swift`.
// - JSON fixtures live in `Resources/MockData/` and are loaded via
//   `Bundle.module.decode(_:)` (see `BundleDecode.swift`).
// - Mocks may simulate latency with `Task.sleep` and can be configured
//   to return errors via constructor flags.

import Foundation

public enum APIError: Error, Equatable, LocalizedError {
    case notFound
    case decodingFailed(String)
    case simulatedFailure

    public var errorDescription: String? {
        switch self {
        case .notFound:
            return "Fichier introuvable dans le bundle."
        case .decodingFailed(let detail):
            return "Échec de décodage : \(detail)"
        case .simulatedFailure:
            return "Erreur simulée (mock)."
        }
    }
}
