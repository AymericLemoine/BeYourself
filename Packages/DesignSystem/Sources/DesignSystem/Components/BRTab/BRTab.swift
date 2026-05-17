import Foundation

/// The 4 navigable destinations in the BeYourself-style tab bar.
/// The center "camera" button is **not** a tab — it's a separate CTA on `BRTabBar`.
public enum BRTab: Hashable, CaseIterable, Sendable {
    case home
    case friends
    case memories
    case profile

    public var title: String {
        switch self {
        case .home:
            return "Home"

        case .friends:
            return "Friends"

        case .memories:
            return "Memories"

        case .profile:
            return "Profile"
        }
    }

    /// SF Symbol name. `profile` returns `nil` because it renders the user's avatar instead.
    public var systemImage: String? {
        switch self {
        case .home:     
            return "house.fill"
            
        case .friends:
            return "person.2.fill"
            
        case .memories:
            return "square.grid.3x3.fill"
            
        case .profile:
            return nil
        }
    }
}
