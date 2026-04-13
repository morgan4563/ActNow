//
//  FetchVideoListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchVideoListUseCase {
    func execute(next: String?, limit: Int?) -> Single<VideoList>
}

final class DefaultFetchVideoListUseCase: FetchVideoListUseCase {

    private let videoRepository: VideoRepository

    init(videoRepository: VideoRepository = DefaultVideoRepository()) {
        self.videoRepository = videoRepository
    }

    func execute(next: String?, limit: Int?) -> Single<VideoList> {
        videoRepository.fetchList(next: next, limit: limit)
    }
}
