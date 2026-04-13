//
//  UploadChatFilesUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol UploadChatFilesUseCase {
    /// filesData: (imageData, fileName, mimeType) 배열. 서버에서 반환된 파일 경로 배열을 반환
    func execute(roomId: String, filesData: [(Data, String, String)]) -> Single<[String]>
}

final class DefaultUploadChatFilesUseCase: UploadChatFilesUseCase {

    private let chatRepository: ChatRepository

    init(chatRepository: ChatRepository = DefaultChatRepository()) {
        self.chatRepository = chatRepository
    }

    func execute(roomId: String, filesData: [(Data, String, String)]) -> Single<[String]> {
        chatRepository.uploadFiles(roomId: roomId, filesData: filesData)
    }
}
