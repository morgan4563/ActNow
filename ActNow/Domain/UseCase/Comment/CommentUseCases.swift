//
//  CommentUseCases.swift
//  ActNow
//

import Foundation
import RxSwift

// MARK: - Create

protocol CreateCommentUseCase {
    func execute(postId: String, content: String, parentCommentId: String?) -> Single<Comment>
}

final class DefaultCreateCommentUseCase: CreateCommentUseCase {

    private let commentRepository: CommentRepository

    init(commentRepository: CommentRepository = DefaultCommentRepository()) {
        self.commentRepository = commentRepository
    }

    func execute(postId: String, content: String, parentCommentId: String?) -> Single<Comment> {
        commentRepository.create(postId: postId, content: content, parentCommentId: parentCommentId)
    }
}

// MARK: - Update

protocol UpdateCommentUseCase {
    func execute(postId: String, commentId: String, content: String) -> Single<Comment>
}

final class DefaultUpdateCommentUseCase: UpdateCommentUseCase {

    private let commentRepository: CommentRepository

    init(commentRepository: CommentRepository = DefaultCommentRepository()) {
        self.commentRepository = commentRepository
    }

    func execute(postId: String, commentId: String, content: String) -> Single<Comment> {
        commentRepository.update(postId: postId, commentId: commentId, content: content)
    }
}

// MARK: - Delete

protocol DeleteCommentUseCase {
    func execute(postId: String, commentId: String) -> Single<Void>
}

final class DefaultDeleteCommentUseCase: DeleteCommentUseCase {

    private let commentRepository: CommentRepository

    init(commentRepository: CommentRepository = DefaultCommentRepository()) {
        self.commentRepository = commentRepository
    }

    func execute(postId: String, commentId: String) -> Single<Void> {
        commentRepository.delete(postId: postId, commentId: commentId)
    }
}
