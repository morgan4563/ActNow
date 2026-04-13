//
//  FetchMyLikedPostsUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchMyLikedPostsUseCase {
    func execute(country: String?, category: String?, limit: Int?, next: String?) -> Single<PostSummaryPaginationList>
}

final class DefaultFetchMyLikedPostsUseCase: FetchMyLikedPostsUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(country: String?, category: String?, limit: Int?, next: String?) -> Single<PostSummaryPaginationList> {
        postRepository.fetchMyLikes(country: country, category: category, limit: limit, next: next)
    }
}
