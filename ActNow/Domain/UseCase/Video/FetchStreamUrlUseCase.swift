//
//  FetchStreamUrlUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchStreamUrlUseCase {
    func execute(videoId: String) -> Single<StreamInfo>
}

final class DefaultFetchStreamUrlUseCase: FetchStreamUrlUseCase {

    private let videoRepository: VideoRepository

    init(videoRepository: VideoRepository = DefaultVideoRepository()) {
        self.videoRepository = videoRepository
    }

    func execute(videoId: String) -> Single<StreamInfo> {
        videoRepository.fetchStreamUrl(videoId: videoId)
    }
}
