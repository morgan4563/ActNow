//
//  ActivityListViewModel.swift
//  ActNow
//

import Foundation
import Observation
import RxSwift

@Observable
final class ActivityListViewModel {

    // MARK: - Input (진입 시 고정)

    let country: Country
    let category: ActivityCategory?

    // MARK: - UI State

    private(set) var banners: [Banner] = []
    private(set) var recommendedActivities: [ActivitySummary] = []
    private(set) var categoryActivities: [ActivitySummary] = []

    /// 추천 카드 description (activityId → description)
    /// Phase 2: 상위 5개 상세 API 병렬 조회 후 저장
    private(set) var activityDescriptions: [String: String] = [:]

    private(set) var isLoading = false
    var errorMessage: String? = nil

    // MARK: - Private

    private let fetchTrigger = PublishSubject<Void>()
    private let disposeBag = DisposeBag()

    private let fetchActivityListUseCase: FetchActivityListUseCase
    private let fetchBannerListUseCase: FetchBannerListUseCase
    private let fetchActivityDetailUseCase: FetchActivityDetailUseCase

    // MARK: - Init

    init(
        country: Country,
        category: ActivityCategory?                           = nil,
        fetchActivityListUseCase: FetchActivityListUseCase    = DefaultFetchActivityListUseCase(),
        fetchBannerListUseCase:   FetchBannerListUseCase      = DefaultFetchBannerListUseCase(),
        fetchActivityDetailUseCase: FetchActivityDetailUseCase = DefaultFetchActivityDetailUseCase()
    ) {
        self.country = country
        self.category = category
        self.fetchActivityListUseCase   = fetchActivityListUseCase
        self.fetchBannerListUseCase     = fetchBannerListUseCase
        self.fetchActivityDetailUseCase = fetchActivityDetailUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() { fetchTrigger.onNext(()) }

    // MARK: - Bind

    private func bind() {
        fetchTrigger
            // Phase 1: 배너 + 액티비티 목록 병렬 조회
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<([Banner], ActivitySummaryList)> in
                guard let self else { return .empty() }

                return Single.zip(
                    self.fetchBannerListUseCase.execute(),
                    self.fetchActivityListUseCase.execute(
                        country: self.country.rawValue,
                        category: self.category?.rawValue,
                        limit: 20,
                        next: nil
                    )
                )
                .asObservable()
                .catch { [weak self] error in
                    print("🔴 [ActivityListVM] Phase1 fetch error:", error)
                    DispatchQueue.main.async { self?.isLoading = false }
                    return .empty()
                }
            }
            .observe(on: MainScheduler.instance)
            // 목록 결과 즉시 UI에 반영 + 추천 목록 저장
            .do(onNext: { [weak self] banners, activityList in
                guard let self else { return }
                self.banners = banners
                let sorted = activityList.data.sorted { $0.keepCount > $1.keepCount }
                self.recommendedActivities = Array(sorted.prefix(5))
                self.categoryActivities    = sorted
            })
            // Phase 2: 추천 상위 5개 상세 병렬 조회 → description 추출
            .flatMapLatest { [weak self] _, _ -> Observable<[String: String]> in
                guard let self, !self.recommendedActivities.isEmpty else {
                    return .just([:])
                }

                let detailRequests = self.recommendedActivities.map { activity in
                    self.fetchActivityDetailUseCase.execute(activityId: activity.id)
                        .map { detail -> (String, String) in
                            (activity.id, detail.description ?? "")
                        }
                        .catchAndReturn((activity.id, ""))
                }

                return Single.zip(detailRequests)
                    .map { pairs in Dictionary(uniqueKeysWithValues: pairs) }
                    .asObservable()
                    .catch { _ in .just([:]) }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] descriptions in
                guard let self else { return }
                self.activityDescriptions = descriptions
                self.isLoading = false
            })
            .disposed(by: disposeBag)
    }
}
