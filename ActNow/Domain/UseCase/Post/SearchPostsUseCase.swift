//
//  SearchPostsUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol SearchPostsUseCase {
    func execute(title: String?) -> Single<[PostSummary]>
}

final class DefaultSearchPostsUseCase: SearchPostsUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(title: String?) -> Single<[PostSummary]> {
        postRepository.search(title: title)
    }
}
