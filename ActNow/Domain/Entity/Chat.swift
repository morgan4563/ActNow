//
//  Chat.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 채팅 메시지
struct ChatMessage: Identifiable {
    let id: String
    let roomId: String
    let content: String
    let createdAt: String
    let updatedAt: String
    let sender: UserSummary
    let files: [String]
}

/// 채팅방
struct ChatRoom: Identifiable {
    let id: String
    let createdAt: String
    let updatedAt: String
    let participants: [UserSummary]
    let lastChat: ChatMessage?
}
