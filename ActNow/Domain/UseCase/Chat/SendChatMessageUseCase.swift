//
//  SendChatMessageUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol SendChatMessageUseCase {
    /// content: 텍스트 내용 (파일만 전송 시 빈 문자열), files: 업로드 완료된 서버 경로 배열
    func execute(roomId: String, content: String, files: [String]?) -> Single<ChatMessage>
}

final class DefaultSendChatMessageUseCase: SendChatMessageUseCase {

    private let chatRepository: ChatRepository

    init(chatRepository: ChatRepository = DefaultChatRepository()) {
        self.chatRepository = chatRepository
    }

    func execute(roomId: String, content: String, files: [String]?) -> Single<ChatMessage> {
        chatRepository.sendMessage(roomId: roomId, content: content, files: files)
    }
}
