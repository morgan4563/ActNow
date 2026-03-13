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
    /// - Parameters:
    ///   - country: 국가 필터 (nil 시 전체)
    ///   - category: 카테고리 필터 (nil 시 전체)
    ///   - maxDistanceMeters: 최대 거리 (미터 단위, nil 시 전체)
    ///   - limit: 페이지 크기
    ///   - next: 커서 (nil 이면 첫 페이지)
    func execute(
        country: String?,
        category: String?,
        maxDistanceMeters: Int?,
        limit: Int?,
        next: String?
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
        maxDistanceMeters: Int?,
        limit: Int?,
        next: String?
    ) -> Single<PostSummaryPaginationList> {
        let maxDistance = maxDistanceMeters.map { String($0) }
        return postRepository.fetchByGeolocation(
            country: country,
            category: category,
            longitude: nil,
            latitude: nil,
            maxDistance: maxDistance,
            limit: limit,
            next: next,
            orderBy: "createdAt"
        )
    }
}
