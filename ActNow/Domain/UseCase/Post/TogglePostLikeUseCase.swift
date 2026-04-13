//
//  TogglePostLikeUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol TogglePostLikeUseCase {
    /// likeStatus: true = 좋아요 추가, false = 좋아요 취소. 변경 후 서버 상태(isLiked)를 반환
    func execute(postId: String, likeStatus: Bool) -> Single<Bool>
}

final class DefaultTogglePostLikeUseCase: TogglePostLikeUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(postId: String, likeStatus: Bool) -> Single<Bool> {
        postRepository.toggleLike(postId: postId, likeStatus: likeStatus)
    }
}
