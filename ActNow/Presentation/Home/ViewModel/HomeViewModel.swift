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

// MARK: - Filter Models

enum Country: String, CaseIterable, Identifiable {
    case korea       = "대한민국"
    case japan       = "일본"
    case philippines = "필리핀"
    case thailand    = "태국"
    case australia   = "호주"

    var id: String { rawValue }

    var flagImage: ActNowImage {
        switch self {
        case .korea:       return .korea
        case .japan:       return .japan
        case .philippines: return .philippines
        case .thailand:    return .thailand
        case .australia:   return .australia
        }
    }
}

enum ActivityCategory: String, CaseIterable, Identifiable {
    case sightseeing = "관광"
    case tour        = "투어"
    case packageTour = "패키지"
    case exciting    = "익사이팅"
    case experience  = "체험"
    case random      = "랜덤"

    var id: String { rawValue }
}

// MARK: - ViewModel

@Observable
final class HomeViewModel {

    // MARK: - Input

    struct Input {
        let viewOnAppear:     PublishRelay<Void>
        let countrySelected:  PublishRelay<Country>
        let categorySelected: PublishRelay<ActivityCategory>
        let distanceChanged:  PublishRelay<Double>
    }

    // MARK: - UI State

    private(set) var selectedCountry:  Country           = .korea
    private(set) var selectedCategory: ActivityCategory? = nil
    private(set) var newActivities:    [ActivitySummary] = []
    private(set) var posts:            [PostSummary]     = []
    private(set) var distanceKM:       Double            = 3.0

    // MARK: - Input 인스턴스

    let input = Input(
        viewOnAppear:     PublishRelay(),
        countrySelected:  PublishRelay(),
        categorySelected: PublishRelay(),
        distanceChanged:  PublishRelay()
    )

    // MARK: - Dependencies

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

    // MARK: - Bind

    private func bind() {

        // ── 1. 상태 업데이트 (fetch보다 먼저 구독하여 순서 보장) ──────────────

        input.countrySelected
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in self?.selectedCountry = $0 })
            .disposed(by: disposeBag)

        input.categorySelected
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] category in
                guard let self else { return }
                selectedCategory = selectedCategory == category ? nil : category
            })
            .disposed(by: disposeBag)

        input.distanceChanged
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in self?.distanceKM = $0 })
            .disposed(by: disposeBag)

        // ── 2. NEW 액티비티 fetch ────────────────────────────────────────────

        Observable.merge(
            input.viewOnAppear.asObservable(),
            input.countrySelected.map { _ in () },
            input.categorySelected.map { _ in () }
        )
        .observe(on: MainScheduler.instance)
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
        .subscribe(onNext: { [weak self] in self?.newActivities = $0 })
        .disposed(by: disposeBag)

        // ── 3. 포스트 fetch ──────────────────────────────────────────────────

        Observable.merge(
            input.viewOnAppear.asObservable(),
            input.countrySelected.map { _ in () },
            input.categorySelected.map { _ in () },
            input.distanceChanged.map { _ in () }
        )
        .observe(on: MainScheduler.instance)
        .flatMapLatest { [weak self] _ -> Observable<PostSummaryPaginationList> in
            guard let self else { return .empty() }
            let distanceMeters = Int(self.distanceKM * 1000)
            return self.fetchPostListUseCase
                .execute(
                    country: self.selectedCountry.rawValue,
                    category: self.selectedCategory?.rawValue,
                    maxDistanceMeters: distanceMeters,
                    limit: 10,
                    next: nil
                )
                .asObservable()
                .catch { error in
                    print("🔴 [HomeVM] fetchPosts error:", error)
                    return .empty()
                }
        }
        .subscribe(onNext: { [weak self] in self?.posts = $0.data })
        .disposed(by: disposeBag)
    }
}
