//
//  CreatePostUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol CreatePostUseCase {
    func execute(
        country: String, category: String, title: String, content: String,
        activityId: String?, latitude: Double, longitude: Double, files: [String]?
    ) -> Single<PostDetail>
}

final class DefaultCreatePostUseCase: CreatePostUseCase {

    private let postRepository: PostRepository

    init(postRepository: PostRepository = DefaultPostRepository()) {
        self.postRepository = postRepository
    }

    func execute(
        country: String, category: String, title: String, content: String,
        activityId: String?, latitude: Double, longitude: Double, files: [String]?
    ) -> Single<PostDetail> {
        postRepository.create(
            country: country, category: category, title: title, content: content,
            activityId: activityId, latitude: latitude, longitude: longitude, files: files
        )
    }
}
