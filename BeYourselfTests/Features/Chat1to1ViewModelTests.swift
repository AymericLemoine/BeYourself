import XCTest
@testable import BeYourself
import API
import Models

@MainActor
final class Chat1to1ViewModelTests: XCTestCase {

    private var chat: StubChatService!

    override func setUp() {
        super.setUp()
        self.chat = StubChatService()
    }

    private func makeSUT(
        friend: User = FeatureTestHelper.alice,
        vibe: Vibe = .melancolie,
        onClose: @escaping () -> Void = {}
    ) -> Chat1to1ViewModel {
        Chat1to1ViewModel(
            friend: friend,
            vibe: vibe,
            chatService: self.chat,
            onClose: onClose
        )
    }

    // MARK: - load()

    func test_load_setsLoadedState_withServiceMessages() async {
        let m1 = FeatureTestHelper.textMessage(id: "1", body: "hi")
        let m2 = FeatureTestHelper.textMessage(id: "2", isFromMe: true, body: "back")
        self.chat.fetchResult = .success([m1, m2])
        let sut = self.makeSUT()

        await sut.load()

        guard case .loaded(let msgs) = sut.state else {
            return XCTFail("expected .loaded, got \(sut.state)")
        }
        XCTAssertEqual(msgs.map(\.id), ["1", "2"])
        XCTAssertEqual(self.chat.fetchCalls, ["user-alice"])
    }

    func test_load_setsErrorState_whenServiceThrows() async {
        self.chat.fetchResult = .failure(FeatureTestHelper.TestError.boom)
        let sut = self.makeSUT()

        await sut.load()

        guard case .error = sut.state else {
            return XCTFail("expected .error, got \(sut.state)")
        }
    }

    func test_load_skipsReload_whenAlreadyLoaded() async {
        self.chat.fetchResult = .success([FeatureTestHelper.textMessage()])
        let sut = self.makeSUT()
        await sut.load()
        XCTAssertEqual(self.chat.fetchCalls.count, 1)

        await sut.load()

        XCTAssertEqual(self.chat.fetchCalls.count, 1, "second load() should be a no-op")
    }

    // MARK: - send()

    func test_send_doesNothing_whenDraftEmpty() async {
        self.chat.fetchResult = .success([])
        let sut = self.makeSUT()
        await sut.load()
        sut.draft = ""

        await sut.send()

        XCTAssertTrue(self.chat.sentTexts.isEmpty)
    }

    func test_send_doesNothing_whenDraftWhitespaceOnly() async {
        self.chat.fetchResult = .success([])
        let sut = self.makeSUT()
        await sut.load()
        sut.draft = "   \n"

        await sut.send()

        XCTAssertTrue(self.chat.sentTexts.isEmpty)
    }

    func test_send_appendsMessage_andClearsDraft_onSuccess() async {
        self.chat.fetchResult = .success([])
        self.chat.nextMessage = FeatureTestHelper.textMessage(id: "sent-1", isFromMe: true, body: "hello")
        let sut = self.makeSUT()
        await sut.load()
        sut.draft = "hello"

        await sut.send()

        XCTAssertEqual(sut.draft, "")
        XCTAssertEqual(self.chat.sentTexts.map(\.body), ["hello"])
        XCTAssertEqual(self.chat.sentTexts.map(\.to), ["user-alice"])

        guard case .loaded(let msgs) = sut.state else {
            return XCTFail("expected .loaded, got \(sut.state)")
        }
        XCTAssertEqual(msgs.map(\.id), ["sent-1"])
    }

    func test_send_trimsDraftWhitespace_beforeSending() async {
        self.chat.fetchResult = .success([])
        let sut = self.makeSUT()
        await sut.load()
        sut.draft = "  spaced  "

        await sut.send()

        XCTAssertEqual(self.chat.sentTexts.first?.body, "spaced")
    }

    // MARK: - sendSticker()

    func test_sendSticker_appendsMessage_throughService() async {
        self.chat.fetchResult = .success([])
        self.chat.nextMessage = FeatureTestHelper.stickerMessage(id: "stk-1", body: "heart.fill")
        let sut = self.makeSUT()
        await sut.load()

        await sut.sendSticker("heart.fill")

        XCTAssertEqual(self.chat.sentStickers.map(\.body), ["heart.fill"])
        XCTAssertEqual(self.chat.sentStickers.map(\.to), ["user-alice"])
        guard case .loaded(let msgs) = sut.state else {
            return XCTFail("expected .loaded, got \(sut.state)")
        }
        XCTAssertEqual(msgs.map(\.id), ["stk-1"])
    }

    // MARK: - Misc

    func test_toggleStickerDrawer_flipsFlag() async {
        let sut = self.makeSUT()
        XCTAssertFalse(sut.isStickerDrawerOpen)

        sut.toggleStickerDrawer()
        XCTAssertTrue(sut.isStickerDrawerOpen)

        sut.toggleStickerDrawer()
        XCTAssertFalse(sut.isStickerDrawerOpen)
    }

    func test_tapClose_invokesCallback() async {
        var closed = false
        let sut = self.makeSUT(onClose: { closed = true })

        sut.tapClose()

        XCTAssertTrue(closed)
    }
}
