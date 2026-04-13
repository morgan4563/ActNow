//
//  VideoShortsViewModel.swift
//  ActNow
//

import Foundation
import RxSwift

@Observable
final class VideoShortsViewModel {

    // MARK: - UI State
    private(set) var videos: [Video] = []
    private(set) var isLoading = false
    private(set) var streamUrls: [String: String] = [:]   // videoId → HLS stream URL
    var errorMessage: String?

    var isLastPage: Bool { !videos.isEmpty && nextCursor.isEmpty }

    /// 현재 보고 있는 비디오 인덱스
    var currentIndex: Int = 0 {
        didSet {
            guard currentIndex != oldValue else { return }
            prefetchStreamUrl(around: currentIndex)
        }
    }

    // MARK: - Private
    private let fetchTrigger      = PublishSubject<Void>()
    private let loadMoreTrigger   = PublishSubject<Void>()
    private let streamTrigger     = PublishSubject<String>()
    private let likeToggleTrigger = PublishSubject<(String, Bool)>()
    private let disposeBag        = DisposeBag()

    private let fetchVideoListUseCase:  FetchVideoListUseCase
    private let fetchStreamUrlUseCase:  FetchStreamUrlUseCase
    private let toggleVideoLikeUseCase: ToggleVideoLikeUseCase
    private var nextCursor: String = ""
    private var isFetchingMore = false

    // MARK: - Init

    init(
        fetchVideoListUseCase:  FetchVideoListUseCase,
        fetchStreamUrlUseCase:  FetchStreamUrlUseCase,
        toggleVideoLikeUseCase: ToggleVideoLikeUseCase
    ) {
        self.fetchVideoListUseCase  = fetchVideoListUseCase
        self.fetchStreamUrlUseCase  = fetchStreamUrlUseCase
        self.toggleVideoLikeUseCase = toggleVideoLikeUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() {
        if videos.isEmpty {
            fetchTrigger.onNext(())
        }
    }

    func loadMoreIfNeeded(currentVideo: Video) {
        guard let last = videos.last,
              last.id == currentVideo.id,
              !nextCursor.isEmpty,
              !isFetchingMore
        else { return }
        loadMoreTrigger.onNext(())
    }

    func toggleLike(videoId: String) {
        applyLikeToggle(videoId: videoId)
        let newStatus = videos.first(where: { $0.id == videoId })?.isLiked ?? true
        likeToggleTrigger.onNext((videoId, newStatus))
    }

    func streamUrl(for videoId: String) -> URL? {
        guard let urlStr = streamUrls[videoId] else { return nil }
        return URL(string: urlStr)
    }

    // MARK: - Bind

    private func bind() {
        // 초기 fetch
        fetchTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<VideoList> in
                guard let self else { return .empty() }
                return self.fetchVideoListUseCase.execute(next: nil, limit: 10)
                    .asObservable()
                    .catch { [weak self] _ in
                        DispatchQueue.main.async { self?.isLoading = false }
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] list in
                guard let self else { return }
                self.videos     = list.data
                self.nextCursor = list.nextCursor
                self.isLoading  = false
                // 첫 번째·두 번째 비디오 스트림 URL prefetch
                if let first = list.data.first { self.streamTrigger.onNext(first.id) }
                if list.data.count > 1         { self.streamTrigger.onNext(list.data[1].id) }
            })
            .disposed(by: disposeBag)

        // 페이지네이션
        loadMoreTrigger
            .do(onNext: { [weak self] in self?.isFetchingMore = true })
            .flatMapLatest { [weak self] _ -> Observable<VideoList> in
                guard let self else { return .empty() }
                return self.fetchVideoListUseCase.execute(next: self.nextCursor, limit: 10)
                    .asObservable()
                    .catch { _ in .empty() }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] list in
                guard let self else { return }
                self.videos.append(contentsOf: list.data)
                self.nextCursor   = list.nextCursor
                self.isFetchingMore = false
            })
            .disposed(by: disposeBag)

        // 스트림 URL 조회
        streamTrigger
            .filter { [weak self] videoId in
                self?.streamUrls[videoId] == nil  // 이미 캐싱된 건 스킵
            }
            .flatMap { [weak self] videoId -> Observable<(String, String)> in
                guard let self else { return .empty() }
                return self.fetchStreamUrlUseCase.execute(videoId: videoId)
                    .map { (videoId, $0.streamUrl) }
                    .asObservable()
                    .catch { _ in .empty() }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] videoId, url in
                self?.streamUrls[videoId] = url
            })
            .disposed(by: disposeBag)

        // 좋아요 토글
        likeToggleTrigger
            .flatMapLatest { [weak self] videoId, likeStatus -> Observable<(String, Bool)> in
                guard let self else { return .empty() }
                return self.toggleVideoLikeUseCase.execute(videoId: videoId, likeStatus: likeStatus)
                    .map { (videoId, $0) }
                    .asObservable()
                    .catch { [weak self] _ in
                        // 실패 시 롤백 (다시 토글해서 원상복구)
                        DispatchQueue.main.async {
                            self?.applyLikeToggle(videoId: videoId)
                        }
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe()
            .disposed(by: disposeBag)
    }

    // MARK: - Helpers

    private func prefetchStreamUrl(around index: Int) {
        let range = max(0, index - 1)...min(videos.count - 1, index + 1)
        for i in range { streamTrigger.onNext(videos[i].id) }
    }

    private func applyLikeToggle(videoId: String) {
        if let idx = videos.firstIndex(where: { $0.id == videoId }) {
            videos[idx].isLiked.toggle()
            videos[idx].likeCount += videos[idx].isLiked ? 1 : -1
        }
    }
}
