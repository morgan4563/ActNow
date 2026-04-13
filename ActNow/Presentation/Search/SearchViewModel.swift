//
//  SearchViewModel.swift
//  ActNow
//

import Foundation
import RxSwift

enum SearchMode {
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
final class SearchViewModel {

    // MARK: - UI State

    var searchText                          = ""
    private(set) var searchMode: SearchMode = .activity
    private(set) var activityResults: [ActivitySummary] = []
    private(set) var postResults: [PostSummary]         = []
    private(set) var isLoading              = false
    private(set) var hasSearched            = false
    var errorMessage: String?

    // MARK: - Computed

    var isEmpty: Bool {
        switch searchMode {
        case .activity: return activityResults.isEmpty
        case .post:     return postResults.isEmpty
        }
    }

    // MARK: - Private

    private let searchTrigger = PublishSubject<String>()
    private let disposeBag    = DisposeBag()

    private let searchActivitiesUseCase: SearchActivitiesUseCase
    private let searchPostsUseCase:      SearchPostsUseCase

    // MARK: - Init

    init(
        searchActivitiesUseCase: SearchActivitiesUseCase,
        searchPostsUseCase:      SearchPostsUseCase
    ) {
        self.searchActivitiesUseCase = searchActivitiesUseCase
        self.searchPostsUseCase      = searchPostsUseCase
        bind()
    }

    // MARK: - Intent

    func search() {
        let keyword = searchText.trimmingCharacters(in: .whitespaces)
        guard !keyword.isEmpty else { return }
        searchTrigger.onNext(keyword)
    }

    func switchMode(_ mode: SearchMode) {
        searchMode = mode
    }

    // MARK: - Bind

    private func bind() {
        searchTrigger
            .do(onNext: { [weak self] _ in
                self?.isLoading    = true
                self?.hasSearched  = true
                self?.errorMessage = nil
            })
            .flatMapLatest { [weak self] keyword -> Observable<([ActivitySummary], [PostSummary])> in
                guard let self else { return .empty() }
                return Observable.zip(
                    self.searchActivitiesUseCase.execute(title: keyword).asObservable().catch { _ in .just([]) },
                    self.searchPostsUseCase.execute(title: keyword).asObservable().catch { _ in .just([]) }
                )
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] activities, posts in
                guard let self else { return }
                self.activityResults = activities
                self.postResults     = posts
                self.isLoading       = false
            })
            .disposed(by: disposeBag)
    }
}
