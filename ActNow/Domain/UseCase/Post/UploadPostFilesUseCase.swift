//
//  UploadPostFilesUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol UploadPostFilesUseCase {
    /// filesData: (imageData, fileName, mimeType) 배열. 서버에서 반환된 파일 경로 배열을 반환
    func execute(filesData: [(Data, String, String)]) -> Single<[String]>
}

final class DefaultUploadPostFilesUseCase: UploadPostFilesUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(filesData: [(Data, String, String)]) -> Single<[String]> {
        postRepository.uploadFiles(filesData: filesData)
    }
}
