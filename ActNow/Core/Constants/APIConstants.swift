//
//  APIConstants.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// API 요청에 사용되는 공통 상수 (헤더 키, HTTP 상태 코드)
enum APIConstants {

    // MARK: - 헤더 키

    enum Header {
        static let sesacKey = "SeSACKey"
        static let authorization = "Authorization"
        static let refreshToken = "RefreshToken"
        static let contentType = "Content-Type"
        static let applicationJSON = "application/json"
        static let multipartFormData = "multipart/form-data"
    }

    // MARK: - HTTP 상태 코드

    enum StatusCode {
        static let success = 200
        static let badRequest = 400            // 잘못된 요청
        static let unauthorized = 401          // 유효하지 않은 액세스 토큰
        static let forbidden = 403             // 유효하지 않은 SeSACKey
        static let conflict = 409              // 중복 데이터 (이메일 등)
        static let expiredRefreshToken = 418   // 리프레시 토큰 만료 → 재로그인
        static let expiredAccessToken = 419    // 액세스 토큰 만료 → 갱신 필요
        static let loginRequired = 420         // 로그인 필요
        static let rateLimited = 429           // 과호출
        static let invalidURL = 444            // 비정상 URL
        static let serverError = 500           // 서버 에러
    }
}
