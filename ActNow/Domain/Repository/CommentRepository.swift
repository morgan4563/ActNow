//
//  CommentRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/posts/{post_id}/comments 경로의 API
protocol CommentRepository {
    func create(postId: String, content: String, parentCommentId: String?) -> Single<Comment>
    func update(postId: String, commentId: String, content: String) -> Single<Comment>
    func delete(postId: String, commentId: String) -> Single<Void>
}
