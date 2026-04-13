//
//  FetchPostListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

// MARK: - Protocol

protocol FetchPostListUseCase {
    func execute(
        country: String?,
        category: String?,
        orderBy: String,
        limit: Int?,
        next: String?,
        maxDistance: String?
    ) -> Single<PostSummaryPaginationList>
}

// MARK: - Implementation

final class DefaultFetchPostListUseCase: FetchPostListUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(
        country: String?,
        category: String?,
        orderBy: String,
        limit: Int?        = 10,
        next: String?      = nil,
        maxDistance: String? = "20000"
    ) -> Single<PostSummaryPaginationList> {
        postRepository.fetchByGeolocation(
            country:     country,
            category:    category,
            longitude:   nil,
            latitude:    nil,
            maxDistance: maxDistance ?? "20000",
            limit:       limit ?? 10,
            next:        next,
            orderBy:     orderBy
        )
    }
}
