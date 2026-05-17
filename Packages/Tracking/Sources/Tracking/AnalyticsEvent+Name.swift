//
//  AnalyticsEvent+Name.swift
//  Tracking
//
//  Created by Aymeric on 17/05/2026.
//


extension AnalyticsEvent {
    
    /// Mixpanel-style snake_case event name.
    public var name: String {
        switch self {
        case .vibePickerOpened:         return "vibe_picker_opened"
        case .vibePickerDismissed:      return "vibe_picker_dismissed"
        case .beyourselfPublished:          return "beyourself_published"
        case .pulseViewed:              return "pulse_viewed"
        case .pulseCardShown:           return "pulse_card_shown"
        case .pulseCardTapped:          return "pulse_card_tapped"
        case .roomEntered:              return "room_entered"
        case .roomCollectiveVibeSent:   return "room_collective_vibe_sent"
        case .roomFriendChatOpened:     return "room_friend_chat_opened"
        case .chatMessageSent:          return "chat_message_sent"
        case .chatStickerDrawerOpened:  return "chat_sticker_drawer_opened"
        case .careModeShown:            return "care_mode_shown"
        case .careModeActionTapped:     return "care_mode_action_tapped"
        }
    }
}
