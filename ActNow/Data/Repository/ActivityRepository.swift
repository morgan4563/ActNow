//
//  ActivityRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

/// /v1/activities 경로의 API
protocol ActivityRepository {
    func fetchList(country: String?, category: String?, limit: Int?, next: String?) -> Single<ActivitySummaryList>
    func fetchDetail(activityId: String) -> Single<ActivityDetail>
    func toggleKeep(activityId: String) -> Single<Bool>
    func fetchNewList(country: String?, category: String?) -> Single<[ActivitySummary]>
    func search(title: String?) -> Single<[ActivitySummary]>
    func fetchMyKeeps(country: String?, category: String?, limit: String?, next: String?) -> Single<ActivitySummaryList>
    func fetchUserReviews(userId: String, country: String?, category: String?, next: String?, limit: Int?) -> Single<UserReviewList>
}

final class DefaultActivityRepository: ActivityRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - GET /v1/activities

    func fetchList(
        country: String?,
        category: String?,
        limit: Int?,
        next: String?
    ) -> Single<ActivitySummaryList> {
        apiClient.request(
            ActivityRouter.fetchList(country: country, category: category, limit: limit, next: next),
            type: ActivitySummaryListResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/activities/{activity_id}

    func fetchDetail(activityId: String) -> Single<ActivityDetail> {
        apiClient.request(
            ActivityRouter.fetchDetail(activityId: activityId),
            type: ActivityDetailResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - POST /v1/activities/{activity_id}/keep

    func toggleKeep(activityId: String) -> Single<Bool> {
        apiClient.request(
            ActivityRouter.toggleKeep(activityId: activityId),
            type: ActivityKeepResponseDTO.self
        )
        .map { $0.keep_status }
    }

    // MARK: - GET /v1/activities/new

    func fetchNewList(
        country: String?,
        category: String?
    ) -> Single<[ActivitySummary]> {
        apiClient.request(
            ActivityRouter.fetchNewList(country: country, category: category),
            type: ActivityDataListResponseDTO.self
        )
        .map { dto in dto.data.map { $0.toDomain() } }
    }

    // MARK: - GET /v1/activities/search

    func search(title: String?) -> Single<[ActivitySummary]> {
        apiClient.request(
            ActivityRouter.search(title: title),
            type: ActivityDataListResponseDTO.self
        )
        .map { dto in dto.data.map { $0.toDomain() } }
    }

    // MARK: - GET /v1/activities/keeps/me

    func fetchMyKeeps(
        country: String?,
        category: String?,
        limit: String?,
        next: String?
    ) -> Single<ActivitySummaryList> {
        apiClient.request(
            ActivityRouter.fetchMyKeeps(country: country, category: category, limit: limit, next: next),
            type: ActivitySummaryListResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/activities/reviews/users/{user_id}

    func fetchUserReviews(
        userId: String,
        country: String?,
        category: String?,
        next: String?,
        limit: Int?
    ) -> Single<UserReviewList> {
        apiClient.request(
            ActivityRouter.fetchUserReviews(userId: userId, country: country, category: category, next: next, limit: limit),
            type: UserReviewListResponseDTO.self
        )
        .map { $0.toDomain() }
    }
}
