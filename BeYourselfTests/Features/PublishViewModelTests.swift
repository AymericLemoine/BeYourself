import XCTest
import Combine
@testable import BeYourself
import API
import Models

@MainActor
final class PublishViewModelTests: XCTestCase {

    private var myFeed: StubMyFeedService!

    override func setUp() {
        super.setUp()
        self.myFeed = StubMyFeedService(seed: FeatureTestHelper.myFeed(hasPostedToday: false))
    }

    private func makeSUT(
        onClose: @escaping () -> Void = {},
        onSend: @escaping (MyBeYourself) -> Void = { _ in }
    ) -> PublishViewModel {
        PublishViewModel(
            myFeedService: self.myFeed,
            onClose: onClose,
            onSend: onSend
        )
    }

    // MARK: - Audience toggle

    func test_toggleAudience_swaps_friendsToEveryone() async {
        let sut = self.makeSUT()
        XCTAssertEqual(sut.draft.audience, .friends)

        sut.toggleAudience()
        XCTAssertEqual(sut.draft.audience, .everyone)

        sut.toggleAudience()
        XCTAssertEqual(sut.draft.audience, .friends)
    }

    // MARK: - Vibe sheet

    func test_tapVibe_opensSheet() async {
        let sut = self.makeSUT()
        XCTAssertFalse(sut.isVibeSheetPresented)

        sut.tapVibe()

        XCTAssertTrue(sut.isVibeSheetPresented)
    }

    func test_selectVibe_setsVibe_andDismissesSheet() async {
        let sut = self.makeSUT()
        sut.tapVibe()

        sut.selectVibe(.evasion)

        XCTAssertEqual(sut.draft.vibe, .evasion)
        XCTAssertFalse(sut.isVibeSheetPresented)
    }

    func test_clearVibe_resetsVibe_andDismissesSheet() async {
        let sut = self.makeSUT()
        sut.selectVibe(.hype)
        sut.tapVibe()

        sut.clearVibe()

        XCTAssertNil(sut.draft.vibe)
        XCTAssertFalse(sut.isVibeSheetPresented)
    }

    // MARK: - tapSend()
    //
    // Design note: on a successful publish the VM does **not** reset
    // `phase` to `.editing` — it stays in `.publishing` until the
    // coordinator dismisses the screen on `onSend`. Only the *failure*
    // path flips back to `.editing` for retry. Tests therefore assert
    // against the observable signal of each path: `onSend` for success,
    // `phase` for failure.

    func test_tapSend_invokesService_andCallsOnSend_onSuccess() async {
        let posted = FeatureTestHelper.myBeYourself()
        self.myFeed.publishResult = .success(posted)
        let exp = self.expectation(description: "onSend invoked")
        var captured: MyBeYourself?
        let sut = self.makeSUT(onSend: {
            captured = $0
            exp.fulfill()
        })

        sut.tapSend()
        await self.fulfillment(of: [exp], timeout: 1.0)

        XCTAssertEqual(self.myFeed.publishedDrafts.count, 1)
        XCTAssertEqual(captured?.id, posted.id)
        XCTAssertEqual(sut.phase, .publishing,
                       "VM stays in .publishing until the coordinator dismisses")
    }

    func test_tapSend_returnsToEditing_onServiceFailure() async {
        self.myFeed.publishResult = .failure(FeatureTestHelper.TestError.boom)
        var captured: MyBeYourself?
        let sut = self.makeSUT(onSend: { captured = $0 })

        sut.tapSend()
        await self.waitForPhase(sut, .editing)

        XCTAssertNil(captured)
        XCTAssertEqual(sut.phase, .editing)
    }

    // MARK: - tapClose

    func test_tapClose_invokesCallback() async {
        var closed = false
        let sut = self.makeSUT(onClose: { closed = true })

        sut.tapClose()

        XCTAssertTrue(closed)
    }

    // MARK: - Helpers

    /// `tapSend` spawns a detached `Task`; we wait for the phase to flip
    /// back to `.editing` (which happens on both success and failure paths).
    private func waitForPhase(
        _ sut: PublishViewModel,
        _ expected: PublishViewModel.Phase,
        timeout: TimeInterval = 1.0
    ) async {
        let exp = self.expectation(description: "phase == \(expected)")
        var cancellable: AnyObject?
        cancellable = sut.$phase
            .sink { phase in
                if phase == expected { exp.fulfill() }
            }
        await self.fulfillment(of: [exp], timeout: timeout)
        _ = cancellable
    }
}
