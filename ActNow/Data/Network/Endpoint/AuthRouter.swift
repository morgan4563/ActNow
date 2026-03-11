//
//  AuthRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/auth 경로 API 라우터
enum AuthRouter: RouterType {

    case refreshToken

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .refreshToken: return "/v1/auth/refresh"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .refreshToken: return .get
        }
    }

    var headers: HTTPHeaders {
        var headers: HTTPHeaders = [
            APIConstants.Header.sesacKey: SecretKey.SecretAPIKey
        ]
        switch self {
        case .refreshToken:
            if let accessToken = TokenStorage.shared.accessToken {
                headers.add(name: APIConstants.Header.authorization, value: accessToken)
            }
            if let refreshToken = TokenStorage.shared.refreshToken {
                headers.add(name: APIConstants.Header.refreshToken, value: refreshToken)
            }
        }
        return headers
    }

    var parameters: (any Encodable)? { nil }

    var queryItems: [URLQueryItem]? { nil }
}
