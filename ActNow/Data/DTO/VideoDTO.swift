//
//  VideoDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - GET /v1/videos (비디오 목록 조회)

struct VideoResponseDTO: Decodable {
    let video_id: String
    let file_name: String
    let title: String
    let description: String
    let duration: Double
    let thumbnail_url: String
    let available_qualities: [String]
    let view_count: Int
    let like_count: Int
    let is_liked: Bool
    let createdAt: String

    func toDomain() -> Video {
        Video(
            id: video_id,
            fileName: file_name,
            title: title,
            description: description,
            duration: duration,
            thumbnailUrl: thumbnail_url,
            availableQualities: available_qualities,
            viewCount: view_count,
            likeCount: like_count,
            isLiked: is_liked,
            createdAt: createdAt
        )
    }
}

struct VideoListResponseDTO: Decodable {
    let data: [VideoResponseDTO]
    let next_cursor: String?

    func toDomain() -> VideoList {
        VideoList(
            data: data.map { $0.toDomain() },
            nextCursor: next_cursor ?? ""
        )
    }
}

// MARK: - GET /v1/videos/{video_id}/stream (스트리밍 URL 조회)

struct StreamQualityDTO: Decodable {
    let quality: String
    let url: String

    func toDomain() -> StreamQuality {
        StreamQuality(quality: quality, url: url.absoluteStreamURL)
    }
}

struct StreamSubtitleDTO: Decodable {
    let language: String
    let name: String
    let is_default: Bool
    let url: String

    func toDomain() -> StreamSubtitle {
        StreamSubtitle(
            language: language,
            name: name,
            isDefault: is_default,
            url: url
        )
    }
}

struct StreamUrlResponseDTO: Decodable {
    let video_id: String
    let stream_url: String
    let qualities: [StreamQualityDTO]
    let subtitles: [StreamSubtitleDTO]

    func toDomain() -> StreamInfo {
        StreamInfo(
            videoId: video_id,
            streamUrl: stream_url.absoluteStreamURL,
            qualities: qualities.map { $0.toDomain() },
            subtitles: subtitles.map { $0.toDomain() }
        )
    }
}

// MARK: - POST /v1/videos/{video_id}/like (비디오 좋아요/취소)

struct VideoLikeRequestBody: Encodable {
    let like_status: Bool
}

struct VideoLikeResponseDTO: Decodable {
    let like_status: Bool
}
