//
//  AuthToken.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 토큰 쌍 (Access + Refresh)
struct AuthToken {
    let accessToken: String
    let refreshToken: String
}

/// 로그인 성공 시 반환되는 결과 (유저 정보 + 토큰)
struct LoginResult {
    let userId: String
    let email: String
    let nick: String
    let profileImage: String?
    let token: AuthToken
}
