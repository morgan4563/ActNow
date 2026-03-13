//
//  FetchNewActivityListUseCase.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

protocol FetchNewActivityListUseCase {
    func execute(country: String?, category: String?) -> Single<[ActivitySummary]>
}

// MARK: - Implementation

final class DefaultFetchNewActivityListUseCase: FetchNewActivityListUseCase {

    private let activityRepository: ActivityRepository

    init(activityRepository: ActivityRepository = DefaultActivityRepository()) {
        self.activityRepository = activityRepository
    }

    func execute(country: String?, category: String?) -> Single<[ActivitySummary]> {
        activityRepository.fetchNewList(country: country, category: category)
    }
}
