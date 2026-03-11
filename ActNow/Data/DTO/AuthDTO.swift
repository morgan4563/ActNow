//
//  AuthDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - GET /v1/auth/refresh

struct TokenRefreshResponseDTO: Decodable {
    let accessToken: String
    let refreshToken: String

    func toDomain() -> AuthToken {
        AuthToken(
            accessToken: accessToken,
            refreshToken: refreshToken
        )
    }
}
