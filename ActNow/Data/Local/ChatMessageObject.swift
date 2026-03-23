//
//  ChatMessageObject.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import Foundation
import RealmSwift

/// Realm 저장용 채팅 메시지 오브젝트
final class ChatMessageObject: Object {

    @Persisted(primaryKey: true) var chatId: String
    @Persisted(indexed: true) var roomId: String
    @Persisted var content: String
    @Persisted var createdAt: String
    @Persisted var senderId: String
    @Persisted var senderNick: String
    @Persisted var senderProfileImage: String?
    @Persisted var files: List<String>

    // MARK: - Convenience Init

    convenience init(from message: ChatMessage) {
        self.init()
        chatId = message.id
        roomId = message.roomId
        content = message.content
        createdAt = message.createdAt
        senderId = message.sender.id
        senderNick = message.sender.nick
        senderProfileImage = message.sender.profileImage
        files.append(objectsIn: message.files)
    }

    // MARK: - To Domain

    func toDomain() -> ChatMessage {
        ChatMessage(
            id: chatId,
            roomId: roomId,
            content: content,
            createdAt: createdAt,
            updatedAt: createdAt,
            sender: UserSummary(
                id: senderId,
                nick: senderNick,
                profileImage: senderProfileImage,
                introduction: nil
            ),
            files: Array(files)
        )
    }
}
