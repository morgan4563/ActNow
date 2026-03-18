//
//  FetchPostDetailUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchPostDetailUseCase {
    func execute(postId: String) -> Single<PostDetail>
}

final class DefaultFetchPostDetailUseCase: FetchPostDetailUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(postId: String) -> Single<PostDetail> {
        postRepository.fetchDetail(postId: postId)
    }
}
