import SwiftUI

/// Circular avatar — loads `photoURL` when present, otherwise initial + color fallback.
public struct BRAvatar: View {
    public enum Size: CaseIterable {
        case feedHeader   // 36pt — post header
        case tabBar       // 24pt — profile slot in BRTabBar
        case realmoji     // 24pt — overlay on photos
        case mini         // 22pt — avatar stack

        var dimension: CGFloat {
            switch self {
            case .feedHeader: return 36
            case .tabBar:     return 24
            case .realmoji:   return 24
            case .mini:       return 22
            }
        }

        var fontSize: CGFloat {
            switch self {
            case .feedHeader: return 14
            case .tabBar:     return 11
            case .realmoji:   return 11
            case .mini:       return 10
            }
        }

        var fontWeight: Font.Weight {
            switch self {
            case .feedHeader, .tabBar: return .semibold
            case .realmoji, .mini:     return .medium
            }
        }
    }

    private let photoURL: URL?
    private let fallback: BRAvatarInitial
    private let size: Size
    private let ringColor: Color?
    private let ringWidth: CGFloat

    public init(
        photoURL: URL? = nil,
        fallback: BRAvatarInitial,
        size: Size = .feedHeader,
        ringColor: Color? = nil,
        ringWidth: CGFloat = 0
    ) {
        self.photoURL = photoURL
        self.fallback = fallback
        self.size = size
        self.ringColor = ringColor
        self.ringWidth = ringWidth
    }

    public var body: some View {
        Group {
            if let url = self.photoURL {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        self.fallbackView
                    }
                }
            } else {
                self.fallbackView
            }
        }
        .frame(width: self.size.dimension, height: self.size.dimension)
        .clipShape(Circle())
        .overlay {
            if let ringColor = self.ringColor, self.ringWidth > 0 {
                Circle().strokeBorder(ringColor, lineWidth: self.ringWidth)
            }
        }
    }

    private var fallbackView: some View {
        ZStack {
            Circle().fill(self.fallback.color)
            Text(self.fallback.initial)
                .font(.system(size: self.size.fontSize, weight: self.size.fontWeight))
                .foregroundStyle(Color.brTextPrimary)
        }
    }
}
