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
    private let likeToggleTrigger    = PublishSubject<(String, Bool)>()

    private let fetchNewActivityListUseCase: FetchNewActivityListUseCase
    private let fetchPostListUseCase: FetchPostListUseCase
    private let postRepository: PostRepository
    private let disposeBag = DisposeBag()

    // MARK: - Init

    init(
        fetchNewActivityListUseCase: FetchNewActivityListUseCase = DefaultFetchNewActivityListUseCase(),
        fetchPostListUseCase: FetchPostListUseCase = DefaultFetchPostListUseCase(),
        postRepository: PostRepository = DefaultPostRepository()
    ) {
        self.fetchNewActivityListUseCase = fetchNewActivityListUseCase
        self.fetchPostListUseCase = fetchPostListUseCase
        self.postRepository = postRepository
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

    func toggleLike(postId: String) {
        // 낙관적 UI: 즉시 토글
        applyLikeToggle(postId: postId)
        let newLikeStatus = posts.first(where: { $0.id == postId })?.isLike ?? true
        likeToggleTrigger.onNext((postId, newLikeStatus))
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
                    .catch { _ in .empty() }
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
                    .catch { _ in .empty() }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] in self?.posts = $0.data })
            .disposed(by: disposeBag)

        // ── 3. Like 토글 API ────────────────────────────────────────────────
        likeToggleTrigger
            .flatMapLatest { [weak self] postId, likeStatus -> Observable<(String, Bool)> in
                guard let self else { return .empty() }
                return self.postRepository
                    .toggleLike(postId: postId, likeStatus: likeStatus)
                    .map { (postId, $0) }
                    .asObservable()
                    .catch { [weak self] error in
                        print("❤️ [Like 토글 실패] \(error)")
                        DispatchQueue.main.async { self?.applyLikeToggle(postId: postId) }
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] postId, isLike in
                self?.postLikeNotification(postId: postId, isLike: isLike)
            })
            .disposed(by: disposeBag)

        // ── 4. 다른 화면에서 Like 변경 시 동기화 ─────────────────────────────
        NotificationCenter.default.rx
            .notification(.postLikeDidChange)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] notification in
                guard let self,
                      let postId = notification.userInfo?["postId"] as? String,
                      let isLike = notification.userInfo?["isLike"] as? Bool,
                      let likeCount = notification.userInfo?["likeCount"] as? Int
                else { return }
                self.syncLikeState(postId: postId, isLike: isLike, likeCount: likeCount)
            })
            .disposed(by: disposeBag)
    }

    // MARK: - Like Helpers

    private func applyLikeToggle(postId: String) {
        if let idx = posts.firstIndex(where: { $0.id == postId }) {
            posts[idx].isLike.toggle()
            posts[idx].likeCount += posts[idx].isLike ? 1 : -1
        }
    }

    private func postLikeNotification(postId: String, isLike: Bool) {
        let likeCount = posts.first(where: { $0.id == postId })?.likeCount ?? 0
        NotificationCenter.default.post(
            name: .postLikeDidChange,
            object: self,
            userInfo: ["postId": postId, "isLike": isLike, "likeCount": likeCount]
        )
    }

    private func syncLikeState(postId: String, isLike: Bool, likeCount: Int) {
        if let idx = posts.firstIndex(where: { $0.id == postId }) {
            posts[idx].isLike = isLike
            posts[idx].likeCount = likeCount
        }
    }
}
