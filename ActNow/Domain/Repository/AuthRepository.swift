//
//  AuthRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/auth 경로의 API
protocol AuthRepository {
    func refreshToken() -> Single<AuthToken>
}
