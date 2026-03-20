//
//  KeepViewModel.swift
//  ActNow
//

import Foundation
import RxSwift
import RxCocoa

enum KeepMode {
    case activity
    case post

    var label: String {
        switch self {
        case .activity: return "액티비티"
        case .post:     return "게시글"
        }
    }
}

@Observable
final class KeepViewModel {

    // MARK: - UI State

    private(set) var keepMode: KeepMode         = .activity
    private(set) var keptActivities: [ActivitySummary]  = []
    private(set) var likedPosts: [PostSummary]          = []
    private(set) var isLoading                  = false
    var errorMessage: String?

    // MARK: - Computed

    var isEmpty: Bool {
        switch keepMode {
        case .activity: return keptActivities.isEmpty
        case .post:     return likedPosts.isEmpty
        }
    }

    // MARK: - Private

    private let fetchTrigger        = PublishSubject<Void>()
    private let keepToggleTrigger   = PublishSubject<String>()
    private let likeToggleTrigger   = PublishSubject<(String, Bool)>()
    private let disposeBag          = DisposeBag()
    private let activityRepository: ActivityRepository
    private let postRepository:     PostRepository

    // MARK: - Init

    init(
        activityRepository: ActivityRepository = DefaultActivityRepository(),
        postRepository:     PostRepository     = DefaultPostRepository()
    ) {
        self.activityRepository = activityRepository
        self.postRepository     = postRepository
        bind()
    }

    /// Preview 전용 — 목데이터를 직접 주입 (bind 미호출 → onAppear 무시)
    init(
        previewMode: KeepMode,
        activities: [ActivitySummary] = [],
        posts: [PostSummary] = []
    ) {
        self.activityRepository = DefaultActivityRepository()
        self.postRepository     = DefaultPostRepository()
        self.keepMode           = previewMode
        self.keptActivities     = activities
        self.likedPosts         = posts
        // bind() 미호출: fetchTrigger 구독자 없음 → onAppear 호출돼도 목데이터 유지
    }

    // MARK: - Intent

    func onAppear()                    { fetchTrigger.onNext(()) }
    func switchMode(_ mode: KeepMode)  { keepMode = mode }

    func toggleKeep(activityId: String) {
        // 낙관적 UI: 즉시 목록에서 제거 (찜 탭이니까 토글 = un-keep)
        keptActivities.removeAll { $0.id == activityId }
        keepToggleTrigger.onNext(activityId)
    }

    func toggleLike(postId: String) {
        // 낙관적 UI: 즉시 토글
        if let idx = likedPosts.firstIndex(where: { $0.id == postId }) {
            likedPosts[idx].isLike.toggle()
            likedPosts[idx].likeCount += likedPosts[idx].isLike ? 1 : -1
            let newLikeStatus = likedPosts[idx].isLike
            likeToggleTrigger.onNext((postId, newLikeStatus))
        }
    }

    // MARK: - Bind

    private func bind() {
        fetchTrigger
            .do(onNext: { [weak self] in
                self?.isLoading = true
                self?.errorMessage = nil
            })
            .flatMapLatest { [weak self] _ -> Observable<([ActivitySummary], [PostSummary])> in
                guard let self else { return .empty() }
                return Observable.zip(
                    self.activityRepository
                        .fetchMyKeeps(country: nil, category: nil, limit: nil, next: nil)
                        .map(\.data)
                        .asObservable()
                        .catch { _ in .just([]) },
                    self.postRepository
                        .fetchMyLikes(country: nil, category: nil, limit: nil, next: nil)
                        .map(\.data)
                        .asObservable()
                        .catch { _ in .just([]) }
                )
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] activities, posts in
                guard let self else { return }
                self.keptActivities = activities
                self.likedPosts     = posts
                self.isLoading      = false
            })
            .disposed(by: disposeBag)

        // ── Keep 토글 API ────────────────────────────────────────────────
        keepToggleTrigger
            .flatMapLatest { [weak self] activityId -> Observable<(String, Bool)> in
                guard let self else { return .empty() }
                return self.activityRepository
                    .toggleKeep(activityId: activityId, keepStatus: false)
                    .map { (activityId, $0) }
                    .asObservable()
                    .catch { [weak self] _ in
                        // API 실패 시 다시 가져오기
                        self?.fetchTrigger.onNext(())
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { activityId, isKeep in
                // 알림 발송 → 다른 화면 동기화
                NotificationCenter.default.post(
                    name: .activityKeepDidChange,
                    object: nil,
                    userInfo: [
                        "activityId": activityId,
                        "isKeep": isKeep,
                        "keepCount": 0
                    ]
                )
            })
            .disposed(by: disposeBag)

        // ── Like 토글 API ──────────────────────────────────────────────────
        likeToggleTrigger
            .flatMapLatest { [weak self] postId, likeStatus -> Observable<(String, Bool)> in
                guard let self else { return .empty() }
                return self.postRepository
                    .toggleLike(postId: postId, likeStatus: likeStatus)
                    .map { (postId, $0) }
                    .asObservable()
                    .catch { [weak self] error in
                        print("❤️ [Like 토글 실패] \(error)")
                        // 실패 시 되돌리기
                        DispatchQueue.main.async {
                            if let idx = self?.likedPosts.firstIndex(where: { $0.id == postId }) {
                                self?.likedPosts[idx].isLike.toggle()
                                self?.likedPosts[idx].likeCount += (self?.likedPosts[idx].isLike ?? false) ? 1 : -1
                            }
                        }
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] postId, isLike in
                let likeCount = self?.likedPosts.first(where: { $0.id == postId })?.likeCount ?? 0
                NotificationCenter.default.post(
                    name: .postLikeDidChange,
                    object: self,
                    userInfo: ["postId": postId, "isLike": isLike, "likeCount": likeCount]
                )
            })
            .disposed(by: disposeBag)

        // ── 다른 화면에서 Like 변경 시 동기화 ─────────────────────────────
        NotificationCenter.default.rx
            .notification(.postLikeDidChange)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] notification in
                guard let self,
                      notification.object as AnyObject !== self,
                      let postId = notification.userInfo?["postId"] as? String,
                      let isLike = notification.userInfo?["isLike"] as? Bool,
                      let likeCount = notification.userInfo?["likeCount"] as? Int
                else { return }
                if let idx = self.likedPosts.firstIndex(where: { $0.id == postId }) {
                    self.likedPosts[idx].isLike = isLike
                    self.likedPosts[idx].likeCount = likeCount
                }
            })
            .disposed(by: disposeBag)
    }
}
