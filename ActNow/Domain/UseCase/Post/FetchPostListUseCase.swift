//
//  FetchPostListUseCase.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

protocol FetchPostListUseCase {
    func execute(
        country: String?,
        category: String?,
        orderBy: String
    ) -> Single<PostSummaryPaginationList>
}

// MARK: - Implementation

final class DefaultFetchPostListUseCase: FetchPostListUseCase {

    private let postRepository: PostRepository

    private static let maxDistance = "20000"   // 20km 고정
    private static let limit       = 10

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(
        country: String?,
        category: String?,
        orderBy: String
    ) -> Single<PostSummaryPaginationList> {
        postRepository.fetchByGeolocation(
            country: country,
            category: category,
            longitude: nil,
            latitude: nil,
            maxDistance: Self.maxDistance,
            limit: Self.limit,
            next: nil,
            orderBy: orderBy
        )
    }
}
