import Foundation

/// The full event catalogue defined in `04-tracking-plan.md`. Each case is a
/// type-safe representation of one wire event: associated values are the
/// per-event properties (the *standard* properties — user_id, session_id…
/// — are merged in by `Tracker` at send time).
///
/// Provider implementations switch on `name` + `properties` and translate to their own SDK format.
public enum AnalyticsEvent: Sendable, Equatable {

    // MARK: Layer 1 — Vibe Picker

    case vibePickerOpened(source: VibePickerSource = .publishScreen)
    case vibePickerDismissed
    /// Existing `beyourself_published` event, extended with vibe context.
    case beyourselfPublished(vibeSelected: Bool, vibeValue: String?, isBonusBeYourself: Bool)

    // MARK: Layer 2 — Vibe Pulse

    case pulseViewed(roomsAvailableCount: Int, userInRoomCount: Int)
    case pulseCardShown(vibe: String, friendCount: Int, cardPosition: Int, userIsInRoom: Bool)
    case pulseCardTapped(vibe: String, friendCount: Int, cardPosition: Int, userIsInRoom: Bool)

    // MARK: Layer 3 — Vibe Room

    case roomEntered(vibe: String, friendCount: Int, entryPoint: RoomEntryPoint)
    case roomCollectiveVibeSent(vibe: String, friendCount: Int)
    case roomFriendChatOpened(
        vibe: String,
        chatType: ChatType,
        entryPoint: ChatEntryPoint,
        unreadCountBeforeOpen: Int
    )

    // MARK: Layer 4 — Chat

    case chatMessageSent(vibe: String, chatType: ChatType, messageType: MessageType)
    case chatStickerDrawerOpened(vibe: String, chatType: ChatType)

    // MARK: Layer 5 — Care Mode

    case careModeShown(triggerReason: CareModeTrigger, melancolieCountLast7Days: Int)
    case careModeActionTapped

}

// MARK: - Typed sub-enums (snake_case raw values match the tracking plan)

public enum VibePickerSource: String, Sendable, Equatable {
    case publishScreen = "publish_screen"
}

public enum RoomEntryPoint: String, Sendable, Equatable {
    case pulse
    case notification
}

public enum ChatType: String, Sendable, Equatable {
    case oneToOne = "1to1"
    case group
}

public enum ChatEntryPoint: String, Sendable, Equatable {
    case cellStrip = "cell_strip"
    case groupChat = "group_chat"
}

public enum MessageType: String, Sendable, Equatable {
    case text, sticker, voice, photo
}

public enum CareModeTrigger: String, Sendable, Equatable {
    case threeInSevenDays   = "3_in_7_days"
    case twoConsecutiveDays = "2_consecutive_days"
}
