//
//  HomeViewModel.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import Foundation
import Observation
import RxSwift
import RxCocoa

// MARK: - ViewModel

@Observable
final class HomeViewModel {

    // MARK: - UI State

    private(set) var selectedCountry:  Country           = .korea
    private(set) var selectedCategory: ActivityCategory? = nil
    private(set) var newActivities:    [ActivitySummary] = []
    private(set) var posts:            [PostSummary]     = []
    private(set) var postSortType:     PostSortType      = .createdAt

    // MARK: - Private

    private let activityFetchTrigger = PublishSubject<Void>()
    private let postFetchTrigger     = PublishSubject<Void>()

    private let fetchNewActivityListUseCase: FetchNewActivityListUseCase
    private let fetchPostListUseCase: FetchPostListUseCase
    private let disposeBag = DisposeBag()

    // MARK: - Init

    init(
        fetchNewActivityListUseCase: FetchNewActivityListUseCase = DefaultFetchNewActivityListUseCase(),
        fetchPostListUseCase: FetchPostListUseCase = DefaultFetchPostListUseCase()
    ) {
        self.fetchNewActivityListUseCase = fetchNewActivityListUseCase
        self.fetchPostListUseCase = fetchPostListUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() {
        activityFetchTrigger.onNext(())
        postFetchTrigger.onNext(())
    }

    func selectCountry(_ country: Country) {
        selectedCountry = country
        activityFetchTrigger.onNext(())
        postFetchTrigger.onNext(())
    }

    func selectCategory(_ category: ActivityCategory) {
        selectedCategory = selectedCategory == category ? nil : category
        activityFetchTrigger.onNext(())
        postFetchTrigger.onNext(())
    }

    func togglePostSort() {
        postSortType.toggle()
        postFetchTrigger.onNext(())
    }

    // MARK: - Bind

    private func bind() {

        // ── 1. NEW 액티비티 fetch ────────────────────────────────────────────
        activityFetchTrigger
            .flatMapLatest { [weak self] _ -> Observable<[ActivitySummary]> in
                guard let self else { return .empty() }
                return self.fetchNewActivityListUseCase
                    .execute(
                        country: self.selectedCountry.rawValue,
                        category: self.selectedCategory?.rawValue
                    )
                    .asObservable()
                    .catch { error in
                        print("🔴 [HomeVM] fetchNewActivities error:", error)
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in self?.newActivities = $0 })
            .disposed(by: disposeBag)

        // ── 2. 포스트 fetch ──────────────────────────────────────────────────
        postFetchTrigger
            .flatMapLatest { [weak self] _ -> Observable<PostSummaryPaginationList> in
                guard let self else { return .empty() }
                return self.fetchPostListUseCase
                    .execute(
                        country: self.selectedCountry.rawValue,
                        category: self.selectedCategory?.rawValue,
                        orderBy: self.postSortType.orderBy
                    )
                    .asObservable()
                    .catch { error in
                        print("🔴 [HomeVM] fetchPosts error:", error)
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in self?.posts = $0.data })
            .disposed(by: disposeBag)
    }
}
