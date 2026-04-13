//
//  PostListViewModel.swift
//  ActNow
//

import Foundation
import Observation
import RxSwift
import RxCocoa

@Observable
final class PostListViewModel {

    // MARK: - UI State

    private(set) var posts:        [PostSummary] = []
    private(set) var isLoading     = false
    private(set) var isLoadingMore = false
    private(set) var hasMore       = true
    var sortType:      PostSortType = .createdAt
    var errorMessage:  String?

    // MARK: - Private

    private let fetchTrigger     = PublishSubject<Void>()
    private let loadMoreTrigger  = PublishSubject<Void>()
    private let likeToggleTrigger = PublishSubject<(String, Bool)>()
    private let disposeBag       = DisposeBag()
    private var nextCursor:      String?

    private let fetchPostListUseCase:  FetchPostListUseCase
    private let togglePostLikeUseCase: TogglePostLikeUseCase

    // MARK: - Init

    init(
        fetchPostListUseCase:  FetchPostListUseCase,
        togglePostLikeUseCase: TogglePostLikeUseCase
    ) {
        self.fetchPostListUseCase  = fetchPostListUseCase
        self.togglePostLikeUseCase = togglePostLikeUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() { fetchTrigger.onNext(()) }

    func reload() {
        nextCursor    = nil
        hasMore       = true
        isLoadingMore = false
        posts         = []
        fetchTrigger.onNext(())
    }

    func toggleSort() {
        sortType.toggle()
        reload()
    }

    func loadMoreIfNeeded(currentId: String) {
        guard hasMore, !isLoadingMore, posts.last?.id == currentId else { return }
        print("📄 [PostList] loadMoreIfNeeded 발화 — currentId: \(currentId), totalPosts: \(posts.count)")
        isLoadingMore = true
        loadMoreTrigger.onNext(())
    }

    func toggleLike(postId: String) {
        // 낙관적 UI: 즉시 토글
        applyLikeToggle(postId: postId)
        let newLikeStatus = posts.first(where: { $0.id == postId })?.isLike ?? true
        likeToggleTrigger.onNext((postId, newLikeStatus))
    }

    // MARK: - Bind

    private func bind() {

        // ── 1. 초기/재로드 fetch ──────────────────────────────────────────────
        fetchTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<PostSummaryPaginationList> in
                guard let self else { return .empty() }
                return self.fetchPostListUseCase
                    .execute(
                        country: nil, category: nil,
                        orderBy: self.sortType.orderBy,
                        limit: 20, next: nil,
                        maxDistance: "99999999"
                    )
                    .asObservable()
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] result in
                guard let self else { return }
                let hasMore = !result.nextCursor.isEmpty && result.nextCursor != "0"
                print("📄 [PostList] fetch 응답 — data: \(result.data.count)개, nextCursor: '\(result.nextCursor)', hasMore: \(hasMore)")
                self.posts      = result.data
                self.nextCursor = hasMore ? result.nextCursor : nil
                self.hasMore    = hasMore
                self.isLoading  = false
            })
            .disposed(by: disposeBag)

        // ── 2. 페이지네이션 ───────────────────────────────────────────────────
        loadMoreTrigger
            .concatMap { [weak self] _ -> Observable<PostSummaryPaginationList> in
                guard let self, let cursor = self.nextCursor else {
                    print("📄 [PostList] loadMore 중단 — cursor nil")
                    return .empty()
                }
                print("📄 [PostList] loadMore 요청 — cursor: '\(cursor)'")
                return self.fetchPostListUseCase
                    .execute(
                        country: nil, category: nil,
                        orderBy: self.sortType.orderBy,
                        limit: 20, next: cursor,
                        maxDistance: "99999999"
                    )
                    .asObservable()
                    .catch { _ in .empty() }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] result in
                guard let self else { return }
                let hasMore = !result.nextCursor.isEmpty && result.nextCursor != "0"
                print("📄 [PostList] loadMore 응답 — data: \(result.data.count)개, nextCursor: '\(result.nextCursor)', hasMore: \(hasMore)")
                self.posts.append(contentsOf: result.data)
                self.nextCursor    = hasMore ? result.nextCursor : nil
                self.hasMore       = hasMore
                self.isLoadingMore = false
            })
            .disposed(by: disposeBag)

        // ── 3. Like 토글 API ─────────────────────────────────────────────────
        likeToggleTrigger
            .flatMapLatest { [weak self] postId, likeStatus -> Observable<(String, Bool)> in
                guard let self else { return .empty() }
                return self.togglePostLikeUseCase
                    .execute(postId: postId, likeStatus: likeStatus)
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
                      notification.object as AnyObject !== self,
                      let postId    = notification.userInfo?["postId"]    as? String,
                      let isLike    = notification.userInfo?["isLike"]    as? Bool,
                      let likeCount = notification.userInfo?["likeCount"] as? Int
                else { return }
                self.syncLikeState(postId: postId, isLike: isLike, likeCount: likeCount)
            })
            .disposed(by: disposeBag)

        // ── 5. 게시글 작성 완료 → 목록 reload ───────────────────────────────
        NotificationCenter.default.rx
            .notification(.postDidCreate)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                print("📄 [PostList] postDidCreate 수신 → reload()")
                self?.reload()
            })
            .disposed(by: disposeBag)

        // ── 6. 게시글 삭제 → 목록에서 제거 ──────────────────────────────────
        NotificationCenter.default.rx
            .notification(.postDidDelete)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] notification in
                guard let self,
                      let postId = notification.userInfo?["postId"] as? String
                else { return }
                self.posts.removeAll { $0.id == postId }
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
            posts[idx].isLike    = isLike
            posts[idx].likeCount = likeCount
        }
    }
}
