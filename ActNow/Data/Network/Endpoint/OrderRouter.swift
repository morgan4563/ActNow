//
//  OrderRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/orders 경로 API 라우터
enum OrderRouter: RouterType {

    /// 주문 생성
    case create(body: OrderCreateRequestDTO)
    /// 주문 내역 조회
    case fetchList

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .create, .fetchList:
            return "/v1/orders"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .create:    return .post
        case .fetchList: return .get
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
        case .create(let body): return body
        case .fetchList:        return nil
        }
    }

    var queryItems: [URLQueryItem]? { nil }
}
