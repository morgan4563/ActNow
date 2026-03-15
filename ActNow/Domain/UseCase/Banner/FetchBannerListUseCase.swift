//
//  FetchBannerListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

// MARK: - Protocol

protocol FetchBannerListUseCase {
    func execute() -> Single<[Banner]>
}

// MARK: - Implementation

final class DefaultFetchBannerListUseCase: FetchBannerListUseCase {

    private let bannerRepository: BannerRepository

    init(bannerRepository: BannerRepository = DefaultBannerRepository()) {
        self.bannerRepository = bannerRepository
    }

    func execute() -> Single<[Banner]> {
        bannerRepository.fetchMain()
    }
}
