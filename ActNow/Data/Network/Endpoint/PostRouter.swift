//
//  PostRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/posts 경로 API 라우터
enum PostRouter: RouterType {

    /// 파일 업로드
    case uploadFiles
    /// 게시글 작성
    case create(body: PostCreateRequestDTO)
    /// 위치기반 게시글 조회
    case fetchByGeolocation(
        country: String?, category: String?,
        longitude: String?, latitude: String?,
        maxDistance: String?, limit: Int?, next: String?, orderBy: String?
    )
    /// 게시글 타이틀 검색
    case search(title: String?)
    /// 게시글 상세 조회
    case fetchDetail(postId: String)
    /// 게시글 수정
    case update(postId: String, body: PostUpdateRequestDTO)
    /// 게시글 삭제
    case delete(postId: String)
    /// 게시글 좋아요/좋아요 취소
    case toggleLike(postId: String, likeStatus: Bool)
    /// 유저가 작성한 게시글 조회
    case fetchByUser(userId: String, country: String?, category: String?, limit: Int?, next: String?)
    /// 내가 좋아요한 게시글 조회
    case fetchMyLikes(country: String?, category: String?, limit: Int?, next: String?)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .uploadFiles:                  return "/v1/posts/files"
        case .create:                       return "/v1/posts"
        case .fetchByGeolocation:           return "/v1/posts/geolocation"
        case .search:                       return "/v1/posts/search"
        case .fetchDetail(let postId):      return "/v1/posts/\(postId)"
        case .update(let postId, _):        return "/v1/posts/\(postId)"
        case .delete(let postId):           return "/v1/posts/\(postId)"
        case .toggleLike(let postId, _):    return "/v1/posts/\(postId)/like"
        case .fetchByUser(let userId, _, _, _, _): return "/v1/posts/users/\(userId)"
        case .fetchMyLikes:                 return "/v1/posts/likes/me"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .uploadFiles, .create, .toggleLike:
            return .post
        case .update:
            return .put
        case .delete:
            return .delete
        case .fetchByGeolocation, .search, .fetchDetail, .fetchByUser, .fetchMyLikes:
            return .get
        }
    }

    var headers: HTTPHeaders {
        var headers: HTTPHeaders = [
            APIConstants.Header.sesacKey: SecretKey.SecretAPIKey
        ]
        if let accessToken = TokenStorage.shared.accessToken {
            headers.add(name: APIConstants.Header.authorization, value: accessToken)
        }
        return headers
    }

    var parameters: (any Encodable)? {
        switch self {
        case .create(let body):                return body
        case .update(_, let body):             return body
        case .toggleLike(_, let likeStatus):   return PostLikeRequestBody(like_status: likeStatus)
        default:                               return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .fetchByGeolocation(let country, let category, let longitude, let latitude,
                                 let maxDistance, let limit, let next, let orderBy):
            var items: [URLQueryItem] = []
            if let country { items.append(URLQueryItem(name: "country", value: country)) }
            if let category { items.append(URLQueryItem(name: "category", value: category)) }
            if let longitude { items.append(URLQueryItem(name: "longitude", value: longitude)) }
            if let latitude { items.append(URLQueryItem(name: "latitude", value: latitude)) }
            if let maxDistance { items.append(URLQueryItem(name: "maxDistance", value: maxDistance)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            if let orderBy { items.append(URLQueryItem(name: "order_by", value: orderBy)) }
            return items.isEmpty ? nil : items

        case .search(let title):
            guard let title else { return nil }
            return [URLQueryItem(name: "title", value: title)]

        case .fetchByUser(_, let country, let category, let limit, let next):
            var items: [URLQueryItem] = []
            if let country { items.append(URLQueryItem(name: "country", value: country)) }
            if let category { items.append(URLQueryItem(name: "category", value: category)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            return items.isEmpty ? nil : items

        case .fetchMyLikes(let country, let category, let limit, let next):
            var items: [URLQueryItem] = []
            if let country { items.append(URLQueryItem(name: "country", value: country)) }
            if let category { items.append(URLQueryItem(name: "category", value: category)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            return items.isEmpty ? nil : items

        default:
            return nil
        }
    }
}
