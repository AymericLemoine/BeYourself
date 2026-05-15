import SwiftUI
import API

#Preview("Feed — loaded (mock)") {
    FeedView(viewModel: FeedViewModel(postService: MockPostService(latency: .zero)))
}
