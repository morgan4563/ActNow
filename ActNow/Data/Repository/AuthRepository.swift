//
//  AuthRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import RxSwift

/// /v1/auth 경로의 API
protocol AuthRepository {
    func refreshToken() -> Single<AuthToken>
}

final class DefaultAuthRepository: AuthRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - GET /v1/auth/refresh

    func refreshToken() -> Single<AuthToken> {
        apiClient.request(AuthRouter.refreshToken, type: TokenRefreshResponseDTO.self)
            .do(onSuccess: { response in
                TokenStorage.shared.accessToken = response.accessToken
                TokenStorage.shared.refreshToken = response.refreshToken
            })
            .map { $0.toDomain() }
    }
}
