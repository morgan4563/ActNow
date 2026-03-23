//
//  Video.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 비디오
struct Video: Identifiable {
    let id: String
    let fileName: String
    let title: String
    let description: String
    let duration: Double
    let thumbnailUrl: String
    let availableQualities: [String]
    let viewCount: Int
    var likeCount: Int
    var isLiked: Bool
    let createdAt: String
}

/// 비디오 목록 + 커서 페이지네이션
struct VideoList {
    let data: [Video]
    let nextCursor: String
}

/// 스트리밍 화질 정보
struct StreamQuality {
    let quality: String
    let url: String
}

/// 자막 정보
struct StreamSubtitle {
    let language: String
    let name: String
    let isDefault: Bool
    let url: String
}

/// 스트리밍 URL 정보
struct StreamInfo {
    let videoId: String
    let streamUrl: String
    let qualities: [StreamQuality]
    let subtitles: [StreamSubtitle]
}
