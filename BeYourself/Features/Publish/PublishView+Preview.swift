import SwiftUI
import DesignSystem

#Preview("Empty vibe") {
    PublishView(
        viewModel: PublishViewModel(myFeedService:  ServiceContainer.preview.myFeedService)
    )
}
