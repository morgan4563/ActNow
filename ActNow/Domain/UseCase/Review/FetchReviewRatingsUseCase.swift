//
//  FetchReviewRatingsUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchReviewRatingsUseCase {
    func execute(activityId: String) -> Single<[ReviewRating]>
}

final class DefaultFetchReviewRatingsUseCase: FetchReviewRatingsUseCase {

    private let reviewRepository: ReviewRepository

    init(reviewRepository: ReviewRepository = DefaultReviewRepository()) {
        self.reviewRepository = reviewRepository
    }

    func execute(activityId: String) -> Single<[ReviewRating]> {
        reviewRepository.fetchRatings(activityId: activityId)
    }
}
