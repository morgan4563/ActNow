//
//  ReviewListViewModel.swift
//  ActNow
//

import Foundation
import Observation
import RxSwift

@Observable
final class ReviewListViewModel {

    // MARK: - UI State

    private(set) var reviews: [ReviewSummary] = []
    private(set) var ratings: [ReviewRating] = []
    private(set) var isLoading: Bool = false
    private(set) var averageRating: Double = 0
    private(set) var totalReviewCount: Int = 0
    var errorMessage: String? = nil

    let activityId: String

    // MARK: - Private

    private let fetchTrigger    = PublishSubject<Void>()
    private let loadMoreTrigger = PublishSubject<Void>()
    private var nextCursor: String? = nil
    private var isLastPage: Bool    = false

    private let fetchReviewListUseCase:    FetchReviewListUseCase
    private let fetchReviewRatingsUseCase: FetchReviewRatingsUseCase
    private let disposeBag = DisposeBag()

    // MARK: - Init

    init(
        activityId: String,
        fetchReviewListUseCase:    FetchReviewListUseCase,
        fetchReviewRatingsUseCase: FetchReviewRatingsUseCase
    ) {
        self.activityId                = activityId
        self.fetchReviewListUseCase    = fetchReviewListUseCase
        self.fetchReviewRatingsUseCase = fetchReviewRatingsUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() {
        fetchTrigger.onNext(())
    }

    func loadMoreIfNeeded(currentReview: ReviewSummary) {
        guard let last = reviews.last,
              last.id == currentReview.id,
              !isLastPage,
              !isLoading else { return }
        loadMoreTrigger.onNext(())
    }

    // MARK: - Bind

    private func bind() {

        // 초기 로드: 별점 + 리뷰 목록 동시 fetch
        fetchTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<([ReviewRating], ReviewSummaryList)> in
                guard let self else { return .empty() }
                let ratingsObs = self.fetchReviewRatingsUseCase
                    .execute(activityId: self.activityId)
                    .asObservable()
                let listObs = self.fetchReviewListUseCase
                    .execute(activityId: self.activityId, next: nil, limit: 20)
                    .asObservable()
                return Observable.zip(ratingsObs, listObs)
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] ratings, list in
                guard let self else { return }
                self.isLoading     = false
                self.ratings       = ratings
                self.reviews       = list.data
                self.nextCursor    = list.nextCursor == "0" ? nil : list.nextCursor
                self.isLastPage    = list.nextCursor == "0"

                let total = ratings.reduce(0) { $0 + $1.count }
                let sum   = ratings.reduce(0) { $0 + $1.rating * $1.count }
                self.totalReviewCount = total
                self.averageRating    = total > 0 ? Double(sum) / Double(total) : 0
            })
            .disposed(by: disposeBag)

        // 페이지네이션
        loadMoreTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<ReviewSummaryList> in
                guard let self, let cursor = self.nextCursor else { return .empty() }
                return self.fetchReviewListUseCase
                    .execute(activityId: self.activityId, next: cursor, limit: 20)
                    .asObservable()
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] list in
                guard let self else { return }
                self.isLoading  = false
                self.reviews.append(contentsOf: list.data)
                self.nextCursor = list.nextCursor == "0" ? nil : list.nextCursor
                self.isLastPage = list.nextCursor == "0"
            })
            .disposed(by: disposeBag)
    }
}
