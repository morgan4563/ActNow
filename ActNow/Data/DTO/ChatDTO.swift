//
//  ChatDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - POST /v1/chats (채팅방 생성)

struct ChatRoomCreateRequestDTO: Encodable {
    let opponent_id: String
}

// MARK: - POST /v1/chats/{room_id} (채팅 보내기)

struct ChatSendRequestDTO: Encodable {
    let content: String
    let files: [String]?
}

// MARK: - 응답 DTO

struct ChatMessageResponseDTO: Decodable {
    let chat_id: String
    let room_id: String
    let content: String
    let createdAt: String
    let updatedAt: String
    let sender: UserInfoResponseDTO
    let files: [String]

    func toDomain() -> ChatMessage {
        ChatMessage(
            id: chat_id,
            roomId: room_id,
            content: content,
            createdAt: createdAt,
            updatedAt: updatedAt,
            sender: sender.toDomain(),
            files: files
        )
    }
}

struct ChatRoomResponseDTO: Decodable {
    let room_id: String
    let createdAt: String
    let updatedAt: String
    let participants: [UserInfoResponseDTO]
    let lastChat: ChatMessageResponseDTO?

    func toDomain() -> ChatRoom {
        ChatRoom(
            id: room_id,
            createdAt: createdAt,
            updatedAt: updatedAt,
            participants: participants.map { $0.toDomain() },
            lastChat: lastChat?.toDomain()
        )
    }
}

struct ChatRoomListResponseDTO: Decodable {
    let data: [ChatRoomResponseDTO]
}

struct ChatListResponseDTO: Decodable {
    let data: [ChatMessageResponseDTO]
}

// MARK: - POST /v1/chats/{room_id}/files

struct ChatFileResponseDTO: Decodable {
    let files: [String]
}
