import XCTest
@testable import Tracking

final class TrackingTests: XCTestCase {

    // MARK: - Event names match the tracking plan (snake_case wire contract)

    func test_eventNames_matchTrackingPlan() {
        let pairs: [(AnalyticsEvent, String)] = [
            (.vibePickerOpened(),                                                    "vibe_picker_opened"),
            (.vibePickerDismissed,                                                   "vibe_picker_dismissed"),
            (.beyourselfPublished(vibeSelected: true, vibeValue: "chill", isBonusBeYourself: false), "beyourself_published"),
            (.pulseViewed(roomsAvailableCount: 0, userInRoomCount: 0),               "pulse_viewed"),
            (.pulseCardShown(vibe: "chill", friendCount: 5, cardPosition: 1, userIsInRoom: true), "pulse_card_shown"),
            (.pulseCardTapped(vibe: "chill", friendCount: 5, cardPosition: 1, userIsInRoom: true), "pulse_card_tapped"),
            (.roomEntered(vibe: "chill", friendCount: 5, entryPoint: .pulse),        "room_entered"),
            (.roomCollectiveVibeSent(vibe: "chill", friendCount: 5),                 "room_collective_vibe_sent"),
            (.roomFriendChatOpened(vibe: "chill", chatType: .oneToOne, entryPoint: .cellStrip, unreadCountBeforeOpen: 2), "room_friend_chat_opened"),
            (.chatMessageSent(vibe: "chill", chatType: .oneToOne, messageType: .text), "chat_message_sent"),
            (.chatStickerDrawerOpened(vibe: "chill", chatType: .oneToOne),           "chat_sticker_drawer_opened"),
            (.careModeShown(triggerReason: .threeInSevenDays, melancolieCountLast7Days: 3), "care_mode_shown"),
            (.careModeActionTapped,                                                  "care_mode_action_tapped"),
        ]
        for (event, expected) in pairs {
            XCTAssertEqual(event.name, expected, "event \(event) should serialize as \(expected)")
        }
    }

    // MARK: - Per-event properties

    func test_beyourselfPublished_serializesAllProperties() {
        let props = AnalyticsEvent
            .beyourselfPublished(vibeSelected: true, vibeValue: "chill", isBonusBeYourself: false)
            .properties

        XCTAssertEqual(props.keys.sorted(), ["is_bonus_beyourself", "vibe_selected", "vibe_value"])
        XCTAssertEqual(props["vibe_selected"] as? Bool, true)
        XCTAssertEqual(props["vibe_value"] as? String, "chill")
        XCTAssertEqual(props["is_bonus_beyourself"] as? Bool, false)
    }

    func test_beyourselfPublished_emitsNSNullForMissingVibe() {
        let props = AnalyticsEvent
            .beyourselfPublished(vibeSelected: false, vibeValue: nil, isBonusBeYourself: false)
            .properties

        XCTAssertTrue(
            props["vibe_value"] is NSNull,
            "nil vibe should serialize as NSNull (wire `null`), not be omitted"
        )
    }

    func test_roomFriendChatOpened_serializesSnakeCaseEnumValues() {
        let props = AnalyticsEvent.roomFriendChatOpened(
            vibe: "chill", chatType: .oneToOne, entryPoint: .cellStrip, unreadCountBeforeOpen: 2
        ).properties

        XCTAssertEqual(props["chat_type"] as? String, "1to1")
        XCTAssertEqual(props["entry_point"] as? String, "cell_strip")
        XCTAssertEqual(props["unread_count_before_open"] as? Int, 2)
    }

    func test_careModeShown_serializesTriggerReason() {
        let props = AnalyticsEvent
            .careModeShown(triggerReason: .twoConsecutiveDays, melancolieCountLast7Days: 2)
            .properties

        XCTAssertEqual(props["trigger_reason"] as? String, "2_consecutive_days")
        XCTAssertEqual(props["melancolie_count_last_7_days"] as? Int, 2)
    }

    // MARK: - Standard properties merge

    func test_payload_mergesStandardProperties_withEventProperties() {
        let tracker = Tracker(
            providers: [],
            standardProperties: StandardProperties(
                userId: "usr_abc",
                sessionId: "ses_xyz",
                appVersion: "5.42.0",
                platform: "ios",
                isExperimentVariant: true,
                experimentId: "vibe_v1_2026q2"
            )
        )

        let payload = tracker.payload(for: .vibePickerOpened())

        XCTAssertEqual(payload.name, "vibe_picker_opened")
        XCTAssertEqual(payload.properties["user_id"]               as? String, "usr_abc")
        XCTAssertEqual(payload.properties["session_id"]            as? String, "ses_xyz")
        XCTAssertEqual(payload.properties["app_version"]           as? String, "5.42.0")
        XCTAssertEqual(payload.properties["platform"]              as? String, "ios")
        XCTAssertEqual(payload.properties["is_experiment_variant"] as? Bool,   true)
        XCTAssertEqual(payload.properties["experiment_id"]         as? String, "vibe_v1_2026q2")
        XCTAssertEqual(payload.properties["source"]                as? String, "publish_screen")
    }

    func test_payload_eventPropertiesOverrideStandardOnesOnCollision() {
        // Defense-in-depth: a future event might re-key "platform" or
        // similar. Verify event-level keys win.
        let tracker = Tracker(
            providers: [],
            standardProperties: StandardProperties(platform: "ios")
        )

        let payload = tracker.payload(for: .pulseCardShown(
            vibe: "chill", friendCount: 5, cardPosition: 1, userIsInRoom: true
        ))

        XCTAssertEqual(payload.properties["platform"] as? String, "ios")
    }

    func test_standardProperties_omitsNilFields() {
        let props = StandardProperties(platform: "ios").asDictionary()
        XCTAssertEqual(props.keys.sorted(), ["platform"])
    }

    // MARK: - Multi-provider fan-out

    func test_track_fansOutToEveryProvider() {
        let provider1 = SpyProvider()
        let provider2 = SpyProvider()
        let tracker = Tracker(providers: [provider1, provider2])

        tracker.track(.vibePickerDismissed)

        XCTAssertEqual(provider1.payloads.map(\.name), ["vibe_picker_dismissed"])
        XCTAssertEqual(provider2.payloads.map(\.name), ["vibe_picker_dismissed"])
    }

    // MARK: - Identity

    func test_identify_updatesUserId_andForwardsToProviders() {
        let provider = SpyProvider()
        let tracker = Tracker(providers: [provider])

        tracker.identify(userId: "usr_new")

        XCTAssertEqual(provider.identifyCalls, ["usr_new"])
        XCTAssertEqual(
            tracker.payload(for: .vibePickerDismissed).properties["user_id"] as? String,
            "usr_new"
        )
    }

    func test_reset_clearsStandardProperties_andForwardsToProviders() {
        let provider = SpyProvider()
        let tracker = Tracker(
            providers: [provider],
            standardProperties: StandardProperties(userId: "usr_old", sessionId: "ses_old")
        )

        tracker.reset()

        XCTAssertEqual(provider.resetCount, 1)
        let payload = tracker.payload(for: .vibePickerDismissed)
        XCTAssertNil(payload.properties["user_id"])
        XCTAssertNil(payload.properties["session_id"])
    }
}

// MARK: - SpyProvider

/// Captures the calls the `Tracker` makes so tests can assert against
/// the fan-out behavior without standing up a real backend.
private final class SpyProvider: TrackingProvider, @unchecked Sendable {
    private(set) var payloads: [TrackingPayload] = []
    private(set) var identifyCalls: [String?] = []
    private(set) var resetCount = 0

    func send(_ payload: TrackingPayload) { self.payloads.append(payload) }
    func identify(userId: String?) { self.identifyCalls.append(userId) }
    func reset() { self.resetCount += 1 }
}
