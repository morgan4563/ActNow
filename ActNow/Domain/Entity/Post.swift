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
    var isLike: Bool
    var likeCount: Int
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
    var isLike: Bool
    var likeCount: Int
    let createdAt: String
    let updatedAt: String
}

// MARK: - PostDetail Helpers

extension PostDetail {

    /// commentId에 해당하는 댓글 또는 대댓글을 제거한 새 PostDetail 반환 (옵티미스틱 삭제용)
    func removingComment(id commentId: String) -> PostDetail {
        let updated = comments
            .filter { $0.id != commentId }
            .map { comment in
                PostComment(
                    id: comment.id,
                    content: comment.content,
                    createdAt: comment.createdAt,
                    creator: comment.creator,
                    replies: comment.replies.filter { $0.id != commentId }
                )
            }
        return PostDetail(
            id: id, country: country, category: category,
            title: title, content: content,
            activity: activity, geolocation: geolocation,
            creator: creator, files: files,
            isLike: isLike, likeCount: likeCount,
            comments: updated,
            createdAt: createdAt, updatedAt: updatedAt
        )
    }
}

/// 게시글 목록 + 커서 페이지네이션
struct PostSummaryPaginationList {
    let data: [PostSummary]
    let nextCursor: String
}

/// Post 관련 알림
extension Notification.Name {
    /// userInfo: ["postId": String, "isLike": Bool, "likeCount": Int]
    static let postLikeDidChange = Notification.Name("postLikeDidChange")
    /// 게시글 작성 완료 — PostListViewModel이 감지하여 reload
    static let postDidCreate     = Notification.Name("postDidCreate")
    /// 게시글 삭제 완료 — userInfo: ["postId": String]
    static let postDidDelete     = Notification.Name("postDidDelete")
}
