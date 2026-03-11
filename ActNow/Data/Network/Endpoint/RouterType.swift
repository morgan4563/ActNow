//
//  RouterType.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// API 엔드포인트 정의 프로토콜
/// - Router enum은 이 프로토콜만 준수하여 엔드포인트 메타데이터를 정의
/// - 실제 URLRequest 조립은 extension 기본 구현이 담당
protocol RouterType: URLRequestConvertible {
    var baseURL: String { get }
    var path: String { get }
    var method: HTTPMethod { get }
    var headers: HTTPHeaders { get }
    /// JSON 바디 (POST/PUT). nil이면 바디 없음
    var parameters: (any Encodable)? { get }
    /// URL 쿼리 파라미터 (GET). nil이면 쿼리 없음
    var queryItems: [URLQueryItem]? { get }
}

// MARK: - Default URLRequest 조립

extension RouterType {
    func asURLRequest() throws -> URLRequest {
        guard let base = URL(string: baseURL) else {
            throw NetworkError.invalidRequest
        }

        let fullURL = base.appendingPathComponent(path)

        var components = URLComponents(url: fullURL, resolvingAgainstBaseURL: false)
        if let queryItems {
            components?.queryItems = queryItems
        }

        guard let url = components?.url else {
            throw NetworkError.invalidRequest
        }

        var request = URLRequest(url: url)
        request.method = method
        request.headers = headers

        if let parameters {
            request.httpBody = try parameters.encodeToData()
            request.setValue(
                APIConstants.Header.applicationJSON,
                forHTTPHeaderField: APIConstants.Header.contentType
            )
        }

        return request
    }
}

// MARK: - Encodable 헬퍼

private extension Encodable {
    /// `any Encodable` 존재 타입을 안전하게 인코딩하기 위한 헬퍼
    func encodeToData() throws -> Data {
        try JSONEncoder().encode(self)
    }
}
