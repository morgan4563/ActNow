//
//  ActivityRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/activities 경로 API 라우터
enum ActivityRouter: RouterType {

    /// 액티비티 목록 조회
    case fetchList(country: String?, category: String?, limit: Int?, next: String?)
    /// 액티비티 상세 조회
    case fetchDetail(activityId: String)
    /// 액티비티 킵/킵 취소
    case toggleKeep(activityId: String, keepStatus: Bool)
    /// NEW 액티비티 목록 조회
    case fetchNewList(country: String?, category: String?)
    /// 액티비티 검색
    case search(title: String?)
    /// 내가 킵한 액티비티 조회
    case fetchMyKeeps(country: String?, category: String?, limit: Int?, next: String?)
    /// 유저가 작성한 리뷰 목록 조회
    case fetchUserReviews(userId: String, country: String?, category: String?, next: String?, limit: Int?)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .fetchList:                    return "/v1/activities"
        case .fetchDetail(let activityId):  return "/v1/activities/\(activityId)"
        case .toggleKeep(let activityId, _): return "/v1/activities/\(activityId)/keep"
        case .fetchNewList:                 return "/v1/activities/new"
        case .search:                       return "/v1/activities/search"
        case .fetchMyKeeps:                 return "/v1/activities/keeps/me"
        case .fetchUserReviews(let userId, _, _, _, _):
            return "/v1/activities/reviews/users/\(userId)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .toggleKeep:
            return .post
        case .fetchList, .fetchDetail, .fetchNewList, .search, .fetchMyKeeps, .fetchUserReviews:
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
        case .toggleKeep(_, let keepStatus):
            return ActivityKeepRequestBody(keep_status: keepStatus)
        default:
            return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .fetchList(let country, let category, let limit, let next):
            var items: [URLQueryItem] = []
            if let country { items.append(URLQueryItem(name: "country", value: country)) }
            if let category { items.append(URLQueryItem(name: "category", value: category)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            return items.isEmpty ? nil : items

        case .fetchNewList(let country, let category):
            var items: [URLQueryItem] = []
            if let country { items.append(URLQueryItem(name: "country", value: country)) }
            if let category { items.append(URLQueryItem(name: "category", value: category)) }
            return items.isEmpty ? nil : items

        case .search(let title):
            guard let title else { return nil }
            return [URLQueryItem(name: "title", value: title)]

        case .fetchMyKeeps(let country, let category, let limit, let next):
            var items: [URLQueryItem] = []
            if let country { items.append(URLQueryItem(name: "country", value: country)) }
            if let category { items.append(URLQueryItem(name: "category", value: category)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            return items.isEmpty ? nil : items

        case .fetchUserReviews(_, let country, let category, let next, let limit):
            var items: [URLQueryItem] = []
            if let country { items.append(URLQueryItem(name: "country", value: country)) }
            if let category { items.append(URLQueryItem(name: "category", value: category)) }
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            return items.isEmpty ? nil : items

        default:
            return nil
        }
    }
}
