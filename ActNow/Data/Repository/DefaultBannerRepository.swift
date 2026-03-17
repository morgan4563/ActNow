//
//  BannerRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

final class DefaultBannerRepository: BannerRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - GET /v1/banners/main

    func fetchMain() -> Single<[Banner]> {
        apiClient.request(BannerRouter.fetchMain, type: BannerListResponseDTO.self)
            .map { dto in dto.data.map { $0.toDomain() } }
    }
}
