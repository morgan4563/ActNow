//
//  KeepViewModel.swift
//  ActNow
//

import Foundation
import RxSwift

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

    var keepMode: KeepMode                      = .activity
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

    func onAppear()               { fetchTrigger.onNext(()) }
    func switchMode(_ mode: KeepMode) { keepMode = mode }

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
    }
}
