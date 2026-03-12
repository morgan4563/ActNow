//
//  PushRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/notifications 경로 API 라우터
enum PushRouter: RouterType {

    /// 푸시 알림 전송 테스트
    case sendPush(body: PushNotificationRequestDTO)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .sendPush: return "/v1/notifications/push"
        }
    }

    var method: HTTPMethod { .post }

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
        case .sendPush(let body): return body
        }
    }

    var queryItems: [URLQueryItem]? { nil }
}
