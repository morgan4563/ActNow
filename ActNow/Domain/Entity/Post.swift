//
//  Post.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 게시글 위치 정보
struct PostGeolocation {
    let longitude: Double
    let latitude: Double
}

/// 게시글 내 액티비티 요약 (Post 전용 — id 필드 사용)
struct PostActivitySummary: Identifiable {
    let id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocation
    let price: ActivityPrice
    let tags: [String]
    let pointReward: Double?
    let isAdvertisement: Bool
    let isKeep: Bool
    let keepCount: Int
}

/// 댓글 대댓글 (reply)
struct CommentReply: Identifiable {
    let id: String
    let content: String
    let createdAt: String
    let creator: UserSummary
}

/// 게시글 댓글
struct PostComment: Identifiable {
    let id: String
    let content: String
    let createdAt: String
    let creator: UserSummary
    let replies: [CommentReply]
}

/// 게시글 상세 정보
struct PostDetail: Identifiable {
    let id: String
    let country: String
    let category: String
    let title: String
    let content: String
    let activity: PostActivitySummary?
    let geolocation: PostGeolocation
    let creator: UserSummary
    let files: [String]
    let isLike: Bool
    let likeCount: Int
    let comments: [PostComment]
    let createdAt: String
    let updatedAt: String
}

/// 게시글 요약 정보 (목록용)
struct PostSummary: Identifiable {
    let id: String
    let country: String
    let category: String
    let title: String
    let content: String
    let activity: PostActivitySummary?
    let geolocation: PostGeolocation
    let creator: UserSummary
    let files: [String]
    let isLike: Bool
    let likeCount: Int
    let createdAt: String
    let updatedAt: String
}

/// 게시글 목록 + 커서 페이지네이션
struct PostSummaryPaginationList {
    let data: [PostSummary]
    let nextCursor: String
}
