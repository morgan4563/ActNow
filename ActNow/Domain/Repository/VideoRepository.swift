//
//  VideoRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/videos 경로의 API
protocol VideoRepository {
    func fetchList(next: String?, limit: Int?) -> Single<VideoList>
    func fetchStreamUrl(videoId: String) -> Single<StreamInfo>
    func toggleLike(videoId: String, likeStatus: Bool) -> Single<Bool>
}
