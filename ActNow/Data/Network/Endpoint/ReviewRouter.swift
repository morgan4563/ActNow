//
//  ReviewRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/activities/{activity_id}/reviews 경로 API 라우터
enum ReviewRouter: RouterType {

    /// 리뷰 파일 업로드
    case uploadFiles(activityId: String)
    /// 리뷰 작성
    case create(activityId: String, body: ReviewCreateRequestDTO)
    /// 리뷰 목록 조회
    case fetchList(activityId: String, next: String?, limit: Int?)
    /// 리뷰 상세 조회
    case fetchDetail(activityId: String, reviewId: String)
    /// 리뷰 수정
    case update(activityId: String, reviewId: String, body: ReviewUpdateRequestDTO)
    /// 리뷰 삭제
    case delete(activityId: String, reviewId: String)
    /// 별점별 리뷰 개수 조회
    case fetchRatings(activityId: String)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .uploadFiles(let activityId):
            return "/v1/activities/\(activityId)/reviews/files"
        case .create(let activityId, _):
            return "/v1/activities/\(activityId)/reviews"
        case .fetchList(let activityId, _, _):
            return "/v1/activities/\(activityId)/reviews"
        case .fetchDetail(let activityId, let reviewId):
            return "/v1/activities/\(activityId)/reviews/\(reviewId)"
        case .update(let activityId, let reviewId, _):
            return "/v1/activities/\(activityId)/reviews/\(reviewId)"
        case .delete(let activityId, let reviewId):
            return "/v1/activities/\(activityId)/reviews/\(reviewId)"
        case .fetchRatings(let activityId):
            return "/v1/activities/\(activityId)/reviews/reviews-ratings"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .uploadFiles, .create:
            return .post
        case .fetchList, .fetchDetail, .fetchRatings:
            return .get
        case .update:
            return .put
        case .delete:
            return .delete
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
        case .create(_, let body):     return body
        case .update(_, _, let body):  return body
        default:                       return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .fetchList(_, let next, let limit):
            var items: [URLQueryItem] = []
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            return items.isEmpty ? nil : items
        default:
            return nil
        }
    }
}
