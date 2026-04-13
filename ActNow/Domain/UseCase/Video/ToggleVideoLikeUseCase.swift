//
//  ToggleVideoLikeUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol ToggleVideoLikeUseCase {
    /// likeStatus: true = 좋아요 추가, false = 좋아요 취소. 변경 후 서버 상태(isLiked)를 반환
    func execute(videoId: String, likeStatus: Bool) -> Single<Bool>
}

final class DefaultToggleVideoLikeUseCase: ToggleVideoLikeUseCase {

    private let videoRepository: VideoRepository

    init(videoRepository: VideoRepository = DefaultVideoRepository()) {
        self.videoRepository = videoRepository
    }

    func execute(videoId: String, likeStatus: Bool) -> Single<Bool> {
        videoRepository.toggleLike(videoId: videoId, likeStatus: likeStatus)
    }
}
