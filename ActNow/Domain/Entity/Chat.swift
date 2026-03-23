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

    /// 실제 텍스트 내용이 있는지 (파일 전용 플레이스홀더 제외)
    var hasTextContent: Bool {
        !content.isEmpty && content != ChatConstants.fileOnlyPlaceholder
    }

    /// 채팅 목록 등에서 표시할 텍스트
    var displayContent: String {
        if content == ChatConstants.fileOnlyPlaceholder {
            return "사진을 보냈습니다."
        }
        return content
    }
}

/// 채팅방
struct ChatRoom: Identifiable {
    let id: String
    let createdAt: String
    let updatedAt: String
    let participants: [UserSummary]
    let lastChat: ChatMessage?
}
