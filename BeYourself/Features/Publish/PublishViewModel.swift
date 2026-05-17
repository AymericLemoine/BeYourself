import Foundation
import Combine
import API
import Models

/// Publish-flow ViewModel. The user has just "captured" a BeYourself (mocked
/// with a bundled illustration) and is on the review screen.
///
/// State is split between:
/// - `draft` — the in-progress payload (audience, vibe) exposed as
///   `@Published` so the view re-renders on each toggle
/// - `phase` — coarse lifecycle: `.editing` → `.publishing` → done
@MainActor
final class PublishViewModel: ObservableObject {

    // MARK: - State
    @Published private(set) var phase: Phase = .editing
    @Published var draft: DraftState = .initial
    @Published var isVibeSheetPresented: Bool = false

    // MARK: - Dependencies
    private let myFeedService: MyFeedService
    private let onClose: () -> Void
    private let onSend: (MyBeYourself) -> Void

    init(
        myFeedService: MyFeedService,
        onClose: @escaping () -> Void = {},
        onSend: @escaping (MyBeYourself) -> Void = { _ in }
    ) {
        self.myFeedService = myFeedService
        self.onClose = onClose
        self.onSend = onSend
    }

    // MARK: - Pill toggles

    /// Toggles audience between `.friends` and `.everyone`.
    func toggleAudience() {
        self.draft.audience = self.draft.audience.toggled()
    }

    // MARK: - Vibe sheet

    func tapVibe() { self.isVibeSheetPresented = true }

    func selectVibe(_ vibe: Vibe) {
        self.draft.vibe = vibe
        self.isVibeSheetPresented = false
    }

    func clearVibe() {
        self.draft.vibe = nil
        self.isVibeSheetPresented = false
    }

    // MARK: - Send

    func tapClose() { self.onClose() }

    func tapSend() {
        guard self.phase == .editing else { return }
        self.phase = .publishing
        Task { [weak self] in
            guard let self else { return }
            do {
                let posted = try await self.myFeedService.publish(self.draft.toBeYourselfDraft())
                self.onSend(posted)
            } catch {
                // V1: just fall back to editing. A real impl would surface a loading animation.
                self.phase = .editing
            }
        }
    }
}
