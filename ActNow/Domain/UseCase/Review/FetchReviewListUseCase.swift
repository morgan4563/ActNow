//
//  FetchReviewListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchReviewListUseCase {
    func execute(activityId: String, next: String?, limit: Int?) -> Single<ReviewSummaryList>
}

final class DefaultFetchReviewListUseCase: FetchReviewListUseCase {

    private let reviewRepository: ReviewRepository

    init(reviewRepository: ReviewRepository = DefaultReviewRepository()) {
        self.reviewRepository = reviewRepository
    }

    func execute(activityId: String, next: String?, limit: Int?) -> Single<ReviewSummaryList> {
        reviewRepository.fetchList(activityId: activityId, next: next, limit: limit)
    }
}
