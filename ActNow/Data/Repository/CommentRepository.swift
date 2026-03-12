//
//  CommentRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

/// /v1/posts/{post_id}/comments 경로의 API
protocol CommentRepository {
    func create(postId: String, content: String, parentCommentId: String?) -> Single<Comment>
    func update(postId: String, commentId: String, content: String) -> Single<Comment>
    func delete(postId: String, commentId: String) -> Single<Void>
}

final class DefaultCommentRepository: CommentRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/posts/{post_id}/comments

    func create(
        postId: String,
        content: String,
        parentCommentId: String?
    ) -> Single<Comment> {
        let dto = CommentCreateRequestDTO(
            parent_comment_id: parentCommentId,
            content: content
        )
        return apiClient.request(
            CommentRouter.create(postId: postId, body: dto),
            type: CommentResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - PUT /v1/posts/{post_id}/comments/{comment_id}

    func update(
        postId: String,
        commentId: String,
        content: String
    ) -> Single<Comment> {
        let dto = CommentUpdateRequestDTO(content: content)
        return apiClient.request(
            CommentRouter.update(postId: postId, commentId: commentId, body: dto),
            type: CommentResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - DELETE /v1/posts/{post_id}/comments/{comment_id}

    func delete(postId: String, commentId: String) -> Single<Void> {
        apiClient.requestWithEmptyResponse(
            CommentRouter.delete(postId: postId, commentId: commentId)
        )
    }
}
