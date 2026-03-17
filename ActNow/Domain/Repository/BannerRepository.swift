//
//  BannerRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/banners 경로의 API
protocol BannerRepository {
    func fetchMain() -> Single<[Banner]>
}
