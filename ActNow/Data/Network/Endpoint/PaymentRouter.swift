//
//  PaymentRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/payments 경로 API 라우터
enum PaymentRouter: RouterType {

    /// 결제 영수증 검증
    case validate(impUid: String)
    /// 결제 영수증 조회
    case fetchReceipt(orderCode: String)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .validate:
            return "/v1/payments/validation"
        case .fetchReceipt(let orderCode):
            return "/v1/payments/\(orderCode)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .validate:     return .post
        case .fetchReceipt: return .get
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
        case .validate(let impUid):
            return PaymentValidationRequestDTO(imp_uid: impUid)
        case .fetchReceipt:
            return nil
        }
    }

    var queryItems: [URLQueryItem]? { nil }
}
