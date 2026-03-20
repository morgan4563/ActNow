//
//  PostDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - 공통 하위 DTO

struct GeolocationResponseDTO: Decodable {
    let longitude: Double
    let latitude: Double

    func toDomain() -> PostGeolocation {
        PostGeolocation(longitude: longitude, latitude: latitude)
    }
}

/// Post 내 Activity 요약 (activity_id 대신 id 사용)
struct ActivitySummaryPostResponseDTO: Decodable {
    let id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocationResponseDTO
    let price: ActivityPriceResponseDTO
    let tags: [String]
    let point_reward: Double?
    let is_advertisement: Bool
    let is_keep: Bool
    let keep_count: Int

    func toDomain() -> PostActivitySummary {
        PostActivitySummary(
            id: id,
            title: title,
            country: country,
            category: category,
            thumbnails: thumbnails.map { $0.absoluteImageURL },
            geolocation: geolocation.toDomain(),
            price: price.toDomain(),
            tags: tags,
            pointReward: point_reward,
            isAdvertisement: is_advertisement,
            isKeep: is_keep,
            keepCount: keep_count
        )
    }
}

/// 댓글 대댓글 (reply) DTO
struct CommentReplyResponseDTO: Decodable {
    let comment_id: String
    let content: String
    let createdAt: String
    let creator: UserInfoResponseDTO

    func toDomain() -> CommentReply {
        CommentReply(
            id: comment_id,
            content: content,
            createdAt: createdAt,
            creator: creator.toDomain()
        )
    }
}

/// 게시글 내 댓글 DTO
struct PostCommentResponseDTO: Decodable {
    let comment_id: String
    let content: String
    let createdAt: String
    let creator: UserInfoResponseDTO
    let replies: [CommentReplyResponseDTO]

    func toDomain() -> PostComment {
        PostComment(
            id: comment_id,
            content: content,
            createdAt: createdAt,
            creator: creator.toDomain(),
            replies: replies.map { $0.toDomain() }
        )
    }
}

// MARK: - POST /v1/posts/files

struct FileResponseDTO: Decodable {
    let files: [String]
}

// MARK: - POST /v1/posts (게시글 작성)

struct PostCreateRequestDTO: Encodable {
    let country: String
    let category: String
    let title: String
    let content: String
    let activity_id: String?
    let latitude: Double
    let longitude: Double
    let files: [String]?
}

// MARK: - PUT /v1/posts/{post_id} (게시글 수정)

struct PostUpdateRequestDTO: Encodable {
    let country: String?
    let category: String?
    let title: String?
    let content: String?
    let activity_id: String?
    let latitude: Double?
    let longitude: Double?
    let files: [String]?
}

// MARK: - GET /v1/posts/{post_id} (게시글 상세), POST /v1/posts (응답)

struct PostResponseDTO: Decodable {
    let post_id: String
    let country: String
    let category: String
    let title: String
    let content: String
    let activity: ActivitySummaryPostResponseDTO?
    let geolocation: GeolocationResponseDTO
    let creator: UserInfoResponseDTO
    let files: [String]
    let is_like: Bool
    let like_count: Double
    let comments: [PostCommentResponseDTO]
    let createdAt: String
    let updatedAt: String

    func toDomain() -> PostDetail {
        PostDetail(
            id: post_id,
            country: country,
            category: category,
            title: title,
            content: content,
            activity: activity?.toDomain(),
            geolocation: geolocation.toDomain(),
            creator: creator.toDomain(),
            files: files.map { $0.absoluteImageURL },
            isLike: is_like,
            likeCount: Int(like_count),
            comments: comments.map { $0.toDomain() },
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - 게시글 요약 (목록용)

struct PostSummaryResponseDTO: Decodable {
    let post_id: String
    let country: String
    let category: String
    let title: String
    let content: String
    let activity: ActivitySummaryPostResponseDTO?
    let geolocation: GeolocationResponseDTO
    let creator: UserInfoResponseDTO
    let files: [String]
    let is_like: Bool
    let like_count: Double
    let createdAt: String
    let updatedAt: String

    func toDomain() -> PostSummary {
        PostSummary(
            id: post_id,
            country: country,
            category: category,
            title: title,
            content: content,
            activity: activity?.toDomain(),
            geolocation: geolocation.toDomain(),
            creator: creator.toDomain(),
            files: files.map { $0.absoluteImageURL },
            isLike: is_like,
            likeCount: Int(like_count),
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - GET /v1/posts/geolocation, /v1/posts/users/{user_id}, /v1/posts/likes/me

struct PostSummaryPaginationResponseDTO: Decodable {
    let data: [PostSummaryResponseDTO]
    let next_cursor: String

    func toDomain() -> PostSummaryPaginationList {
        PostSummaryPaginationList(
            data: data.map { $0.toDomain() },
            nextCursor: next_cursor
        )
    }
}

// MARK: - GET /v1/posts/search

struct PostSummaryListResponseDTO: Decodable {
    let data: [PostSummaryResponseDTO]
}

// MARK: - POST /v1/posts/{post_id}/like

struct PostLikeRequestBody: Encodable {
    let like_status: Bool
}

struct PostLikeResponseDTO: Decodable {
    let like_status: Bool
}
