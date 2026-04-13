//
//  CreateChatRoomUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol CreateChatRoomUseCase {
    func execute(opponentId: String) -> Single<ChatRoom>
}

final class DefaultCreateChatRoomUseCase: CreateChatRoomUseCase {

    private let chatRepository: ChatRepository

    init(chatRepository: ChatRepository = DefaultChatRepository()) {
        self.chatRepository = chatRepository
    }

    func execute(opponentId: String) -> Single<ChatRoom> {
        chatRepository.createRoom(opponentId: opponentId)
    }
}
