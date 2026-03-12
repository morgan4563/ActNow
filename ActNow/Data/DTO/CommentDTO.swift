//
//  CommentDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - POST /v1/posts/{post_id}/comments (댓글/대댓글 작성)

struct CommentCreateRequestDTO: Encodable {
    let parent_comment_id: String?
    let content: String
}

// MARK: - PUT /v1/posts/{post_id}/comments/{comment_id} (댓글/대댓글 수정)

struct CommentUpdateRequestDTO: Encodable {
    let content: String
}

// MARK: - 응답 DTO

struct CommentResponseDTO: Decodable {
    let comment_id: String
    let content: String
    let createdAt: String
    let creator: UserInfoResponseDTO

    func toDomain() -> Comment {
        Comment(
            id: comment_id,
            content: content,
            createdAt: createdAt,
            creator: creator.toDomain()
        )
    }
}
