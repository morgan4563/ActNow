//
//  FetchChatRoomListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchChatRoomListUseCase {
    func execute() -> Single<[ChatRoom]>
}

final class DefaultFetchChatRoomListUseCase: FetchChatRoomListUseCase {

    private let chatRepository: ChatRepository

    init(chatRepository: ChatRepository = DefaultChatRepository()) {
        self.chatRepository = chatRepository
    }

    func execute() -> Single<[ChatRoom]> {
        chatRepository.fetchRoomList()
    }
}
