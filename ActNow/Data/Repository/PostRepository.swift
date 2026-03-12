//
//  PostRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire
import RxSwift

/// /v1/posts 경로의 API
protocol PostRepository {
    func uploadFiles(filesData: [(Data, String, String)]) -> Single<[String]>
    func create(body: PostCreateRequestDTO) -> Single<PostDetail>
    func fetchByGeolocation(
        country: String?, category: String?,
        longitude: String?, latitude: String?,
        maxDistance: String?, limit: Int?, next: String?, orderBy: String?
    ) -> Single<PostSummaryPaginationList>
    func search(title: String?) -> Single<[PostSummary]>
    func fetchDetail(postId: String) -> Single<PostDetail>
    func update(postId: String, body: PostUpdateRequestDTO) -> Single<PostDetail>
    func delete(postId: String) -> Single<Void>
    func toggleLike(postId: String) -> Single<Bool>
    func fetchByUser(userId: String, country: String?, category: String?, limit: Int?, next: String?) -> Single<PostSummaryPaginationList>
    func fetchMyLikes(country: String?, category: String?, limit: Int?, next: String?) -> Single<PostSummaryPaginationList>
}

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

    func create(body: PostCreateRequestDTO) -> Single<PostDetail> {
        apiClient.request(PostRouter.create(body: body), type: PostResponseDTO.self)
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

    func update(postId: String, body: PostUpdateRequestDTO) -> Single<PostDetail> {
        apiClient.request(PostRouter.update(postId: postId, body: body), type: PostResponseDTO.self)
            .map { $0.toDomain() }
    }

    // MARK: - DELETE /v1/posts/{post_id}

    func delete(postId: String) -> Single<Void> {
        apiClient.requestWithEmptyResponse(PostRouter.delete(postId: postId))
    }

    // MARK: - POST /v1/posts/{post_id}/like

    func toggleLike(postId: String) -> Single<Bool> {
        apiClient.request(PostRouter.toggleLike(postId: postId), type: PostLikeResponseDTO.self)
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
