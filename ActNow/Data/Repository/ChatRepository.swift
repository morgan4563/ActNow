//
//  ChatRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire
import RxSwift

/// /v1/chats 경로의 API
protocol ChatRepository {
    func createRoom(opponentId: String) -> Single<ChatRoom>
    func fetchRoomList() -> Single<[ChatRoom]>
    func sendMessage(roomId: String, content: String, files: [String]?) -> Single<ChatMessage>
    func fetchHistory(roomId: String, next: String?) -> Single<[ChatMessage]>
    func uploadFiles(roomId: String, filesData: [(Data, String, String)]) -> Single<[String]>
}

final class DefaultChatRepository: ChatRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/chats

    func createRoom(opponentId: String) -> Single<ChatRoom> {
        apiClient.request(
            ChatRouter.createRoom(opponentId: opponentId),
            type: ChatRoomResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/chats

    func fetchRoomList() -> Single<[ChatRoom]> {
        apiClient.request(ChatRouter.fetchRoomList, type: ChatRoomListResponseDTO.self)
            .map { dto in dto.data.map { $0.toDomain() } }
    }

    // MARK: - POST /v1/chats/{room_id}

    func sendMessage(roomId: String, content: String, files: [String]?) -> Single<ChatMessage> {
        let dto = ChatSendRequestDTO(content: content, files: files)
        return apiClient.request(
            ChatRouter.sendMessage(roomId: roomId, body: dto),
            type: ChatMessageResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/chats/{room_id}

    func fetchHistory(roomId: String, next: String?) -> Single<[ChatMessage]> {
        apiClient.request(
            ChatRouter.fetchHistory(roomId: roomId, next: next),
            type: ChatListResponseDTO.self
        )
        .map { dto in dto.data.map { $0.toDomain() } }
    }

    // MARK: - POST /v1/chats/{room_id}/files

    func uploadFiles(roomId: String, filesData: [(Data, String, String)]) -> Single<[String]> {
        apiClient.upload(
            ChatRouter.uploadFiles(roomId: roomId),
            multipartFormData: { formData in
                for (data, fileName, mimeType) in filesData {
                    formData.append(data, withName: "files", fileName: fileName, mimeType: mimeType)
                }
            },
            type: ChatFileResponseDTO.self
        )
        .map { $0.files }
    }
}
