//
//  UserRouter.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// /v1/users 경로 API 라우터
enum UserRouter: RouterType {

    case validateEmail(email: String)
    case join(body: JoinRequestDTO)
    case login(body: LoginRequestDTO)
    case kakaoLogin(body: KakaoLoginRequestDTO)
    case appleLogin(body: AppleLoginRequestDTO)
    case logout
    case updateDeviceToken(body: DeviceTokenRequestDTO)
    case myProfile
    case updateProfile(body: UpdateProfileRequestDTO)
    case uploadProfileImage
    case searchUsers(nick: String)

    // MARK: - RouterType

    var baseURL: String { BaseURL.activityURL }

    var path: String {
        switch self {
        case .validateEmail:      return "/v1/users/validation/email"
        case .join:               return "/v1/users/join"
        case .login:              return "/v1/users/login"
        case .kakaoLogin:         return "/v1/users/login/kakao"
        case .appleLogin:         return "/v1/users/login/apple"
        case .logout:             return "/v1/users/logout"
        case .updateDeviceToken:  return "/v1/users/deviceToken"
        case .myProfile:          return "/v1/users/me/profile"
        case .updateProfile:      return "/v1/users/me/profile"
        case .uploadProfileImage: return "/v1/users/profile/image"
        case .searchUsers:        return "/v1/users/search"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .validateEmail, .join, .login, .kakaoLogin, .appleLogin,
             .logout, .uploadProfileImage:
            return .post
        case .myProfile, .searchUsers:
            return .get
        case .updateDeviceToken, .updateProfile:
            return .put
        }
    }

    var headers: HTTPHeaders {
        var headers: HTTPHeaders = [
            APIConstants.Header.sesacKey: SecretKey.SecretAPIKey
        ]
        switch self {
        // 인증 불필요
        case .validateEmail, .join, .login, .kakaoLogin, .appleLogin:
            break
        // 인증 필요 (AuthInterceptor가 최신 토큰으로 덮어씀)
        default:
            if let accessToken = TokenStorage.shared.accessToken {
                headers.add(name: APIConstants.Header.authorization, value: accessToken)
            }
        }
        return headers
    }

    var parameters: (any Encodable)? {
        switch self {
        case .validateEmail(let email):    return EmailValidationRequestDTO(email: email)
        case .join(let body):              return body
        case .login(let body):             return body
        case .kakaoLogin(let body):        return body
        case .appleLogin(let body):        return body
        case .updateDeviceToken(let body): return body
        case .updateProfile(let body):     return body
        default:                           return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .searchUsers(let nick):
            return [URLQueryItem(name: "nick", value: nick)]
        default:
            return nil
        }
    }
}
