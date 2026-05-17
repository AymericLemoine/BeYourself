import XCTest
@testable import BeYourself
import API
import Models

@MainActor
final class VibeRoomViewModelTests: XCTestCase {

    private func makeSUT(
        room: VibeRoom = FeatureTestHelper.room(),
        onClose: @escaping () -> Void = {},
        onOpenGroupChat: @escaping (VibeRoom) -> Void = { _ in },
        onOpenDM: @escaping (User, VibeRoom) -> Void = { _, _ in }
    ) -> VibeRoomViewModel {
        VibeRoomViewModel(
            room: room,
            onClose: onClose,
            onOpenGroupChat: onOpenGroupChat,
            onOpenDM: onOpenDM
        )
    }

    func test_init_setsLoadedState_andExposesRoom() async {
        let room = FeatureTestHelper.room(vibe: .hype, friends: 4)
        let sut = self.makeSUT(room: room)

        XCTAssertEqual(sut.state, .loaded(room))
        XCTAssertEqual(sut.room.vibe, .hype)
        XCTAssertEqual(sut.room.participants.count, 4)
    }

    func test_tapClose_invokesCallback() async {
        var closed = false
        let sut = self.makeSUT(onClose: { closed = true })

        sut.tapClose()

        XCTAssertTrue(closed)
    }

    func test_tapGroupChat_invokesCallback_withCurrentRoom() async {
        let room = FeatureTestHelper.room(vibe: .melancolie)
        var opened: VibeRoom?
        let sut = self.makeSUT(room: room, onOpenGroupChat: { opened = $0 })

        sut.tapGroupChat()

        XCTAssertEqual(opened?.vibe, .melancolie)
    }

    func test_tapDM_invokesCallback_withUserAndRoom() async {
        let room = FeatureTestHelper.room(vibe: .focus)
        var captured: (User, VibeRoom)?
        let sut = self.makeSUT(room: room, onOpenDM: { captured = ($0, $1) })

        sut.tapDM(FeatureTestHelper.bob)

        XCTAssertEqual(captured?.0.id, "user-bob")
        XCTAssertEqual(captured?.1.vibe, .focus)
    }
}
