//
//  UpdatePostUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol UpdatePostUseCase {
    func execute(
        postId: String,
        country: String?, category: String?, title: String?, content: String?,
        activityId: String?, latitude: Double?, longitude: Double?, files: [String]?
    ) -> Single<PostDetail>
}

final class DefaultUpdatePostUseCase: UpdatePostUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(
        postId: String,
        country: String?, category: String?, title: String?, content: String?,
        activityId: String?, latitude: Double?, longitude: Double?, files: [String]?
    ) -> Single<PostDetail> {
        postRepository.update(
            postId: postId,
            country: country, category: category, title: title, content: content,
            activityId: activityId, latitude: latitude, longitude: longitude, files: files
        )
    }
}
