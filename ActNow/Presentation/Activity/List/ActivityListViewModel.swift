//
//  ActivityListViewModel.swift
//  ActNow
//

import Foundation
import Observation
import RxSwift
import RxCocoa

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
    private let keepToggleTrigger = PublishSubject<(String, Bool)>()
    private let disposeBag = DisposeBag()

    private let fetchActivityListUseCase: FetchActivityListUseCase
    private let fetchBannerListUseCase: FetchBannerListUseCase
    private let fetchActivityDetailUseCase: FetchActivityDetailUseCase
    private let activityRepository: ActivityRepository

    // MARK: - Init

    init(
        country: Country,
        category: ActivityCategory?                           = nil,
        fetchActivityListUseCase: FetchActivityListUseCase    = DefaultFetchActivityListUseCase(),
        fetchBannerListUseCase:   FetchBannerListUseCase      = DefaultFetchBannerListUseCase(),
        fetchActivityDetailUseCase: FetchActivityDetailUseCase = DefaultFetchActivityDetailUseCase(),
        activityRepository: ActivityRepository                = DefaultActivityRepository()
    ) {
        self.country = country
        self.category = category
        self.fetchActivityListUseCase   = fetchActivityListUseCase
        self.fetchBannerListUseCase     = fetchBannerListUseCase
        self.fetchActivityDetailUseCase = fetchActivityDetailUseCase
        self.activityRepository         = activityRepository
        bind()
    }

    // MARK: - Intent

    func onAppear() { fetchTrigger.onNext(()) }

    func toggleKeep(activityId: String) {
        // 낙관적 UI: 즉시 토글
        applyKeepToggle(activityId: activityId)
        // 토글 후의 상태 = 서버에 보낼 값
        let newKeepStatus = categoryActivities.first(where: { $0.id == activityId })?.isKeep
            ?? recommendedActivities.first(where: { $0.id == activityId })?.isKeep
            ?? true
        keepToggleTrigger.onNext((activityId, newKeepStatus))
    }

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
                .catch { [weak self] _ in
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

        // ── Keep 토글 API ────────────────────────────────────────────────
        keepToggleTrigger
            .flatMapLatest { [weak self] activityId, keepStatus -> Observable<(String, Bool)> in
                guard let self else { return .empty() }
                return self.activityRepository
                    .toggleKeep(activityId: activityId, keepStatus: keepStatus)
                    .map { (activityId, $0) }
                    .asObservable()
                    .catch { [weak self] error in
                        // API 실패 시 되돌리기
                        print("❤️ [Keep 토글 실패] \(error)")
                        DispatchQueue.main.async { self?.applyKeepToggle(activityId: activityId) }
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] activityId, isKeep in
                // 서버 응답으로 최종 확정 + 알림 발송
                self?.postKeepNotification(activityId: activityId, isKeep: isKeep)
            })
            .disposed(by: disposeBag)

        // ── 다른 화면(Detail 등)에서 Keep 변경 시 동기화 ─────────────────
        NotificationCenter.default.rx
            .notification(.activityKeepDidChange)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] notification in
                guard let self,
                      let activityId = notification.userInfo?["activityId"] as? String,
                      let isKeep = notification.userInfo?["isKeep"] as? Bool,
                      let keepCount = notification.userInfo?["keepCount"] as? Int
                else { return }
                self.syncKeepState(activityId: activityId, isKeep: isKeep, keepCount: keepCount)
            })
            .disposed(by: disposeBag)
    }

    // MARK: - Keep Helpers

    /// 낙관적 UI: 로컬 배열에서 isKeep/keepCount 즉시 토글
    private func applyKeepToggle(activityId: String) {
        if let idx = recommendedActivities.firstIndex(where: { $0.id == activityId }) {
            recommendedActivities[idx].isKeep.toggle()
            recommendedActivities[idx].keepCount += recommendedActivities[idx].isKeep ? 1 : -1
        }
        if let idx = categoryActivities.firstIndex(where: { $0.id == activityId }) {
            categoryActivities[idx].isKeep.toggle()
            categoryActivities[idx].keepCount += categoryActivities[idx].isKeep ? 1 : -1
        }
    }

    /// 서버 확정 후 알림 발송
    private func postKeepNotification(activityId: String, isKeep: Bool) {
        let keepCount = categoryActivities.first(where: { $0.id == activityId })?.keepCount
            ?? recommendedActivities.first(where: { $0.id == activityId })?.keepCount
            ?? 0
        NotificationCenter.default.post(
            name: .activityKeepDidChange,
            object: self,
            userInfo: ["activityId": activityId, "isKeep": isKeep, "keepCount": keepCount]
        )
    }

    /// 외부 알림으로 keep 상태 동기화 (자기 자신이 보낸 알림은 무시)
    private func syncKeepState(activityId: String, isKeep: Bool, keepCount: Int) {
        if let idx = recommendedActivities.firstIndex(where: { $0.id == activityId }) {
            recommendedActivities[idx].isKeep = isKeep
            recommendedActivities[idx].keepCount = keepCount
        }
        if let idx = categoryActivities.firstIndex(where: { $0.id == activityId }) {
            categoryActivities[idx].isKeep = isKeep
            categoryActivities[idx].keepCount = keepCount
        }
    }
}
