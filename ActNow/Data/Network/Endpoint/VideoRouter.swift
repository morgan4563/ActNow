//
//  VideoRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/videos 경로 API 라우터
enum VideoRouter: RouterType {

    /// 비디오 목록 조회
    case fetchList(next: String?, limit: Int?)
    /// 스트리밍 URL 조회
    case fetchStreamUrl(videoId: String)
    /// 비디오 좋아요/좋아요 취소
    case toggleLike(videoId: String, likeStatus: Bool)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .fetchList:
            return "/v1/videos"
        case .fetchStreamUrl(let videoId):
            return "/v1/videos/\(videoId)/stream"
        case .toggleLike(let videoId, _):
            return "/v1/videos/\(videoId)/like"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .fetchList, .fetchStreamUrl:
            return .get
        case .toggleLike:
            return .post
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
        case .toggleLike(_, let likeStatus):
            return VideoLikeRequestBody(like_status: likeStatus)
        default:
            return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .fetchList(let next, let limit):
            var items: [URLQueryItem] = []
            if let next { items.append(URLQueryItem(name: "next", value: next)) }
            if let limit { items.append(URLQueryItem(name: "limit", value: String(limit))) }
            return items.isEmpty ? nil : items
        default:
            return nil
        }
    }
}
