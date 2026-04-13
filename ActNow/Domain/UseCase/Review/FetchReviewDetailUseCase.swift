//
//  FetchReviewDetailUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchReviewDetailUseCase {
    func execute(activityId: String, reviewId: String) -> Single<UserReview>
}

final class DefaultFetchReviewDetailUseCase: FetchReviewDetailUseCase {

    private let reviewRepository: ReviewRepository

    init(reviewRepository: ReviewRepository = DefaultReviewRepository()) {
        self.reviewRepository = reviewRepository
    }

    func execute(activityId: String, reviewId: String) -> Single<UserReview> {
        reviewRepository.fetchDetail(activityId: activityId, reviewId: reviewId)
    }
}
