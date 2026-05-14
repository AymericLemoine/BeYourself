// Models package — plain `Codable` value types shared across the app.
//
// Conventions:
// - `struct`, `Codable`, `Equatable`, `Hashable` where it makes sense
// - `Identifiable` for anything rendered in a list
// - No service logic, no SwiftUI, no Combine
// - Static `fixture` builders live in a separate `+Fixture.swift` file
//   (kept inside `#if DEBUG` so they don't ship in Release).
