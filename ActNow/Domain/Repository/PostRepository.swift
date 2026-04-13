//
//  PostRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/posts 경로의 API
protocol PostRepository {
    func uploadFiles(filesData: [(Data, String, String)]) -> Single<[String]>
    func create(
        country: String, category: String, title: String, content: String,
        activityId: String?, latitude: Double, longitude: Double, files: [String]?
    ) -> Single<PostDetail>
    func fetchByGeolocation(
        country: String?, category: String?,
        longitude: String?, latitude: String?,
        maxDistance: String?, limit: Int?, next: String?, orderBy: String?
    ) -> Single<PostSummaryPaginationList>
    func search(title: String?) -> Single<[PostSummary]>
    func fetchDetail(postId: String) -> Single<PostDetail>
    func update(
        postId: String,
        country: String?, category: String?, title: String?, content: String?,
        activityId: String?, latitude: Double?, longitude: Double?, files: [String]?
    ) -> Single<PostDetail>
    func delete(postId: String) -> Single<Void>
    func toggleLike(postId: String, likeStatus: Bool) -> Single<Bool>
    func fetchByUser(userId: String, country: String?, category: String?, limit: Int?, next: String?) -> Single<PostSummaryPaginationList>
    func fetchMyLikes(country: String?, category: String?, limit: Int?, next: String?) -> Single<PostSummaryPaginationList>
}
