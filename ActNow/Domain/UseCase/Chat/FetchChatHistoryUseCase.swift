//
//  FetchChatHistoryUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchChatHistoryUseCase {
    func execute(roomId: String, next: String?) -> Single<[ChatMessage]>
}

final class DefaultFetchChatHistoryUseCase: FetchChatHistoryUseCase {

    private let chatRepository: ChatRepository

    init(chatRepository: ChatRepository = DefaultChatRepository()) {
        self.chatRepository = chatRepository
    }

    func execute(roomId: String, next: String?) -> Single<[ChatMessage]> {
        chatRepository.fetchHistory(roomId: roomId, next: next)
    }
}
