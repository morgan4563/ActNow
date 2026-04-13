//
//  DeletePostUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol DeletePostUseCase {
    func execute(postId: String) -> Single<Void>
}

final class DefaultDeletePostUseCase: DeletePostUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(postId: String) -> Single<Void> {
        postRepository.delete(postId: postId)
    }
}
