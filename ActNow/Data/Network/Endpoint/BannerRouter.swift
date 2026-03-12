//
//  BannerRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/banners 경로 API 라우터
enum BannerRouter: RouterType {

    /// 배너 목록 조회
    case fetchMain

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .fetchMain: return "/v1/banners/main"
        }
    }

    var method: HTTPMethod { .get }

    var headers: HTTPHeaders {
        var headers: HTTPHeaders = [
            APIConstants.Header.sesacKey: SecretKey.SecretAPIKey
        ]
        if let accessToken = TokenStorage.shared.accessToken {
            headers.add(name: APIConstants.Header.authorization, value: accessToken)
        }
        return headers
    }

    var parameters: (any Encodable)? { nil }
    var queryItems: [URLQueryItem]? { nil }
}
