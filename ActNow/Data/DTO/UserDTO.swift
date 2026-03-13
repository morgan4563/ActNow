//
//  UserDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - POST /v1/users/validation/email

struct EmailValidationRequestDTO: Encodable {
    let email: String
}

struct EmailValidationResponseDTO: Decodable {
    let message: String
}

// MARK: - POST /v1/users/join

struct JoinRequestDTO: Encodable {
    let email: String
    let password: String
    let nick: String
    let phoneNum: String?
    let introduction: String?
    let deviceToken: String?
}

struct JoinResponseDTO: Decodable {
    let user_id: String
    let email: String
    let nick: String
    let accessToken: String
    let refreshToken: String

    func toDomain() -> LoginResult {
        LoginResult(
            userId: user_id,
            email: email,
            nick: nick,
            profileImage: nil,
            token: AuthToken(
                accessToken: accessToken,
                refreshToken: refreshToken
            )
        )
    }
}

// MARK: - POST /v1/users/login

struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
    let deviceToken: String?
}

struct LoginResponseDTO: Decodable {
    let user_id: String
    let email: String
    let nick: String
    let profileImage: String?
    let accessToken: String
    let refreshToken: String

    func toDomain() -> LoginResult {
        LoginResult(
            userId: user_id,
            email: email,
            nick: nick,
            profileImage: profileImage?.absoluteImageURL,
            token: AuthToken(
                accessToken: accessToken,
                refreshToken: refreshToken
            )
        )
    }
}

// MARK: - POST /v1/users/login/kakao

struct KakaoLoginRequestDTO: Encodable {
    let oauthToken: String
    let deviceToken: String?
}

// MARK: - POST /v1/users/login/apple

struct AppleLoginRequestDTO: Encodable {
    let idToken: String
    let deviceToken: String?
}

// MARK: - PUT /v1/users/deviceToken

struct DeviceTokenRequestDTO: Encodable {
    let deviceToken: String
}

// MARK: - GET /v1/users/me/profile

struct MyProfileResponseDTO: Decodable {
    let user_id: String
    let email: String
    let nick: String
    let profileImage: String?
    let phoneNum: String?
    let introduction: String?

    func toDomain() -> User {
        User(
            id: user_id,
            email: email,
            nick: nick,
            profileImage: profileImage?.absoluteImageURL,
            phoneNum: phoneNum,
            introduction: introduction
        )
    }
}

// MARK: - PUT /v1/users/me/profile

struct UpdateProfileRequestDTO: Encodable {
    let nick: String?
    let profileImage: String?
    let phoneNum: String?
    let introduction: String?
}

// MARK: - POST /v1/users/profile/image

struct ProfileImageResponseDTO: Decodable {
    let profileImage: String
}

// MARK: - GET /v1/users/search

struct UserSummaryDTO: Decodable {
    let user_id: String
    let nick: String
    let profileImage: String?
    let introduction: String?

    func toDomain() -> UserSummary {
        UserSummary(
            id: user_id,
            nick: nick,
            profileImage: profileImage?.absoluteImageURL,
            introduction: introduction
        )
    }
}

struct UserSearchResponseDTO: Decodable {
    let data: [UserSummaryDTO]
}
