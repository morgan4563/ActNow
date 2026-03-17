//
//  ChatRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/chats 경로의 API
protocol ChatRepository {
    func createRoom(opponentId: String) -> Single<ChatRoom>
    func fetchRoomList() -> Single<[ChatRoom]>
    func sendMessage(roomId: String, content: String, files: [String]?) -> Single<ChatMessage>
    func fetchHistory(roomId: String, next: String?) -> Single<[ChatMessage]>
    func uploadFiles(roomId: String, filesData: [(Data, String, String)]) -> Single<[String]>
}
