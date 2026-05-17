//
//  AnalyticsEvent+Properties.swift
//  Tracking
//
//  Created by Aymeric on 17/05/2026.
//

import Foundation

extension AnalyticsEvent {

    /// Dictionary of properties per event
    public var properties: [String: any Sendable] {
        switch self {
        case .vibePickerOpened(let source):
            return ["source": source.rawValue]

        case .vibePickerDismissed:
            return [:]

        case .beyourselfPublished(let vibeSelected, let vibeValue, let isBonus):
            return [
                "vibe_selected": vibeSelected,
                "vibe_value": vibeValue ?? NSNull(),
                "is_bonus_beyourself": isBonus
            ]

        case .pulseViewed(let roomsAvailable, let userInRoom):
            return [
                "rooms_available_count": roomsAvailable,
                "user_in_room_count": userInRoom
            ]

        case .pulseCardShown(let vibe, let friendCount, let position, let userIsInRoom),
             .pulseCardTapped(let vibe, let friendCount, let position, let userIsInRoom):
            return [
                "vibe": vibe,
                "friend_count": friendCount,
                "card_position": position,
                "user_is_in_room": userIsInRoom
            ]

        case .roomEntered(let vibe, let friendCount, let entryPoint):
            return [
                "vibe": vibe,
                "friend_count": friendCount,
                "entry_point": entryPoint.rawValue
            ]

        case .roomCollectiveVibeSent(let vibe, let friendCount):
            return [
                "vibe": vibe,
                "friend_count": friendCount
            ]

        case .roomFriendChatOpened(let vibe, let chatType, let entryPoint, let unread):
            return [
                "vibe": vibe,
                "chat_type": chatType.rawValue,
                "entry_point": entryPoint.rawValue,
                "unread_count_before_open": unread
            ]

        case .chatMessageSent(let vibe, let chatType, let messageType):
            return [
                "vibe": vibe,
                "chat_type": chatType.rawValue,
                "message_type": messageType.rawValue
            ]

        case .chatStickerDrawerOpened(let vibe, let chatType):
            return [
                "vibe": vibe,
                "chat_type": chatType.rawValue
            ]

        case .careModeShown(let trigger, let count):
            return [
                "trigger_reason": trigger.rawValue,
                "melancolie_count_last_7_days": count
            ]

        case .careModeActionTapped:
            return [:]
        }
    }
}
