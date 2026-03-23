//
//  VideoRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

final class DefaultVideoRepository: VideoRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - GET /v1/videos

    func fetchList(next: String?, limit: Int?) -> Single<VideoList> {
        apiClient.request(
            VideoRouter.fetchList(next: next, limit: limit),
            type: VideoListResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/videos/{video_id}/stream

    func fetchStreamUrl(videoId: String) -> Single<StreamInfo> {
        apiClient.request(
            VideoRouter.fetchStreamUrl(videoId: videoId),
            type: StreamUrlResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - POST /v1/videos/{video_id}/like

    func toggleLike(videoId: String, likeStatus: Bool) -> Single<Bool> {
        apiClient.request(
            VideoRouter.toggleLike(videoId: videoId, likeStatus: likeStatus),
            type: VideoLikeResponseDTO.self
        )
        .map { $0.like_status }
    }
}
