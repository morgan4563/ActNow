//
//  ReviewRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/activities/{activity_id}/reviews 경로의 API
protocol ReviewRepository {
    func uploadFiles(activityId: String, filesData: [(Data, String, String)]) -> Single<[String]>
    func create(activityId: String, body: ReviewCreateRequestDTO) -> Single<UserReview>
    func fetchList(activityId: String, next: String?, limit: Int?) -> Single<ReviewSummaryList>
    func fetchDetail(activityId: String, reviewId: String) -> Single<UserReview>
    func update(activityId: String, reviewId: String, body: ReviewUpdateRequestDTO) -> Single<UserReview>
    func delete(activityId: String, reviewId: String) -> Single<Void>
    func fetchRatings(activityId: String) -> Single<[ReviewRating]>
}
