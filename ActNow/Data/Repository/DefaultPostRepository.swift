//
//  PostRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire
import RxSwift

final class DefaultPostRepository: PostRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/posts/files

    func uploadFiles(filesData: [(Data, String, String)]) -> Single<[String]> {
        apiClient.upload(
            PostRouter.uploadFiles,
            multipartFormData: { formData in
                for (data, fileName, mimeType) in filesData {
                    formData.append(data, withName: "files", fileName: fileName, mimeType: mimeType)
                }
            },
            type: FileResponseDTO.self
        )
        .map { $0.files }
    }

    // MARK: - POST /v1/posts

    func create(
        country: String, category: String, title: String, content: String,
        activityId: String?, latitude: Double, longitude: Double, files: [String]?
    ) -> Single<PostDetail> {
        let body = PostCreateRequestDTO(
            country: country, category: category, title: title, content: content,
            activity_id: activityId, latitude: latitude, longitude: longitude, files: files
        )
        return apiClient.request(PostRouter.create(body: body), type: PostResponseDTO.self)
            .map { $0.toDomain() }
    }

    // MARK: - GET /v1/posts/geolocation

    func fetchByGeolocation(
        country: String?, category: String?,
        longitude: String?, latitude: String?,
        maxDistance: String?, limit: Int?, next: String?, orderBy: String?
    ) -> Single<PostSummaryPaginationList> {
        apiClient.request(
            PostRouter.fetchByGeolocation(
                country: country, category: category,
                longitude: longitude, latitude: latitude,
                maxDistance: maxDistance, limit: limit, next: next, orderBy: orderBy
            ),
            type: PostSummaryPaginationResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/posts/search

    func search(title: String?) -> Single<[PostSummary]> {
        apiClient.request(PostRouter.search(title: title), type: PostSummaryListResponseDTO.self)
            .map { dto in dto.data.map { $0.toDomain() } }
    }

    // MARK: - GET /v1/posts/{post_id}

    func fetchDetail(postId: String) -> Single<PostDetail> {
        apiClient.request(PostRouter.fetchDetail(postId: postId), type: PostResponseDTO.self)
            .map { $0.toDomain() }
    }

    // MARK: - PUT /v1/posts/{post_id}

    func update(
        postId: String,
        country: String?, category: String?, title: String?, content: String?,
        activityId: String?, latitude: Double?, longitude: Double?, files: [String]?
    ) -> Single<PostDetail> {
        let body = PostUpdateRequestDTO(
            country: country, category: category, title: title, content: content,
            activity_id: activityId, latitude: latitude, longitude: longitude, files: files
        )
        return apiClient.request(PostRouter.update(postId: postId, body: body), type: PostResponseDTO.self)
            .map { $0.toDomain() }
    }

    // MARK: - DELETE /v1/posts/{post_id}

    func delete(postId: String) -> Single<Void> {
        apiClient.requestWithEmptyResponse(PostRouter.delete(postId: postId))
    }

    // MARK: - POST /v1/posts/{post_id}/like

    func toggleLike(postId: String, likeStatus: Bool) -> Single<Bool> {
        apiClient.request(PostRouter.toggleLike(postId: postId, likeStatus: likeStatus), type: PostLikeResponseDTO.self)
            .map { $0.like_status }
    }

    // MARK: - GET /v1/posts/users/{user_id}

    func fetchByUser(
        userId: String,
        country: String?,
        category: String?,
        limit: Int?,
        next: String?
    ) -> Single<PostSummaryPaginationList> {
        apiClient.request(
            PostRouter.fetchByUser(userId: userId, country: country, category: category, limit: limit, next: next),
            type: PostSummaryPaginationResponseDTO.self
        )
        .map { $0.toDomain() }
    }

    // MARK: - GET /v1/posts/likes/me

    func fetchMyLikes(
        country: String?,
        category: String?,
        limit: Int?,
        next: String?
    ) -> Single<PostSummaryPaginationList> {
        apiClient.request(
            PostRouter.fetchMyLikes(country: country, category: category, limit: limit, next: next),
            type: PostSummaryPaginationResponseDTO.self
        )
        .map { $0.toDomain() }
    }
}
