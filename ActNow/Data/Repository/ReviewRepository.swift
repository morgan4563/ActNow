//
//  ReviewRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire
import RxSwift

/// /v1/activities/{activity_id}/reviews 경로의 API
protocol ReviewRepository {
    func uploadFiles(activityId: String, filesData: [(Data, String, String)]) -> Single<[String]>
    func create(activityId: String, body: ReviewCreateRequestDTO) -> Single<UserReview>
    func fetchList(activityId: String, next: String?, limit: Int?) -> Single<ReviewListResponseDTO>
    func fetchDetail(activityId: String, reviewId: String) -> Single<UserReview>
    func update(activityId: String, reviewId: String, body: ReviewUpdateRequestDTO) -> Single<UserReview>
    func delete(activityId: String, reviewId: String) -> Single<Void>
    func fetchRatings(activityId: String) -> Single<[ReviewRatingResponseDTO]>
}

final class DefaultReviewRepository: ReviewRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/activities/{activity_id}/reviews/files

    func uploadFiles(
        activityId: String,
        filesData: [(Data, String, String)]
    ) -> Single<[String]> {
        apiClient.upload(
            ReviewRouter.uploadFiles(activityId: activityId),
            multipartFormData: { formData in
                for (data, fileName, mimeType) in filesData {
                    formData.append(data, withName: "files", fileName: fileName, mimeType: mimeType)
                }
            },
            type: ReviewImageResponseDTO.self
        )
        .map { $0.review_image_urls }
    }

    // MARK: - POST /v1/activities/{activity_id}/reviews

    func create(activityId: String, body: ReviewCreateRequestDTO) -> Single<UserReview> {
        apiClient.request(
            ReviewRouter.create(activityId: activityId, body: body),
            type: UserReviewResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/activities/{activity_id}/reviews

    func fetchList(activityId: String, next: String?, limit: Int?) -> Single<ReviewListResponseDTO> {
        apiClient.request(
            ReviewRouter.fetchList(activityId: activityId, next: next, limit: limit),
            type: ReviewListResponseDTO.self
        )
    }

    // MARK: - GET /v1/activities/{activity_id}/reviews/{review_id}

    func fetchDetail(activityId: String, reviewId: String) -> Single<UserReview> {
        apiClient.request(
            ReviewRouter.fetchDetail(activityId: activityId, reviewId: reviewId),
            type: UserReviewResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - PUT /v1/activities/{activity_id}/reviews/{review_id}

    func update(activityId: String, reviewId: String, body: ReviewUpdateRequestDTO) -> Single<UserReview> {
        apiClient.request(
            ReviewRouter.update(activityId: activityId, reviewId: reviewId, body: body),
            type: UserReviewResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - DELETE /v1/activities/{activity_id}/reviews/{review_id}

    func delete(activityId: String, reviewId: String) -> Single<Void> {
        apiClient.requestWithEmptyResponse(
            ReviewRouter.delete(activityId: activityId, reviewId: reviewId)
        )
    }

    // MARK: - GET /v1/activities/{activity_id}/reviews/reviews-ratings

    func fetchRatings(activityId: String) -> Single<[ReviewRatingResponseDTO]> {
        apiClient.request(
            ReviewRouter.fetchRatings(activityId: activityId),
            type: ReviewRatingListResponseDTO.self
        )
        .map { $0.data }
    }
}
