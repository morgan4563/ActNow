//
//  NetworkError.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 서버 응답 상태 코드를 매핑한 에러 타입
/// - `from(statusCode:)` 팩토리 메서드로 상태 코드에서 변환
enum NetworkError: Error, LocalizedError {

    // MARK: - 클라이언트 에러

    case invalidRequest
    case decodingFailed
    case noData

    // MARK: - 서버 상태 코드 에러

    case invalidInput             // 400
    case invalidAccessToken       // 401
    case forbidden                // 403
    case conflict                 // 409 (이미 가입된 이메일 등)
    case notOrderOwner            // 445 (계정이 주문자와 일치하지 않음)
    case refreshTokenExpired      // 418
    case accessTokenExpired       // 419
    case loginRequired            // 420
    case rateLimited              // 429
    case invalidURL               // 444
    case serverError              // 500

    // MARK: - 알 수 없는 에러

    case unknown(statusCode: Int, message: String?)

    // MARK: - 에러 메시지

    var errorDescription: String? {
        switch self {
        case .invalidRequest:
            return "잘못된 요청입니다."
        case .decodingFailed:
            return "데이터 파싱에 실패했습니다."
        case .noData:
            return "데이터가 없습니다."
        case .invalidInput:
            return "입력값을 확인해주세요."
        case .invalidAccessToken:
            return "인증 정보가 유효하지 않습니다."
        case .forbidden:
            return "권한이 없습니다."
        case .conflict:
            return "이미 존재하는 데이터입니다."
        case .notOrderOwner:
            return "계정이 주문자와 일치하지 않습니다."
        case .refreshTokenExpired:
            return "로그인이 만료되었습니다. 다시 로그인해주세요."
        case .accessTokenExpired:
            return "인증이 만료되었습니다."
        case .loginRequired:
            return "로그인이 필요합니다."
        case .rateLimited:
            return "과호출입니다. 잠시 후 다시 시도해주세요."
        case .invalidURL:
            return "잘못된 URL 요청입니다."
        case .serverError:
            return "서버 오류가 발생했습니다."
        case .unknown(_, let message):
            return message ?? "알 수 없는 오류가 발생했습니다."
        }
    }

    // MARK: - 상태 코드 → NetworkError 변환

    static func from(statusCode: Int, message: String? = nil) -> NetworkError {
        // 서버에서 직접 내려준 메시지가 있으면 우선 사용
        if let message, !message.isEmpty {
            return .unknown(statusCode: statusCode, message: message)
        }
        switch statusCode {
        case 400: return .invalidInput
        case 401: return .invalidAccessToken
        case 403: return .forbidden
        case 409: return .conflict
        case 445: return .notOrderOwner
        case 418: return .refreshTokenExpired
        case 419: return .accessTokenExpired
        case 420: return .loginRequired
        case 429: return .rateLimited
        case 444: return .invalidURL
        case 500: return .serverError
        default:  return .unknown(statusCode: statusCode, message: message)
        }
    }
}
