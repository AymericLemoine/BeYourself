import SwiftUI
import API

#Preview("Feed — loaded (mock)") {
    FeedView(
        viewModel: FeedViewModel(
            postService: MockPostService(latency: .zero),
            myFeedService: MockMyFeedService(publishLatency: .zero),
            vibeRoomsService: MockVibeRoomsService(latency: .zero),
            careModeService: MockCareModeService(latency: .zero)
        )
    )
}
