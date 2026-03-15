//
//  FetchActivityListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

// MARK: - Protocol

protocol FetchActivityListUseCase {
    func execute(country: String?, category: String?, limit: Int?, next: String?) -> Single<ActivitySummaryList>
}

// MARK: - Implementation

final class DefaultFetchActivityListUseCase: FetchActivityListUseCase {

    private let activityRepository: ActivityRepository

    init(activityRepository: ActivityRepository = DefaultActivityRepository()) {
        self.activityRepository = activityRepository
    }

    func execute(
        country: String?,
        category: String?,
        limit: Int?,
        next: String?
    ) -> Single<ActivitySummaryList> {
        activityRepository.fetchList(country: country, category: category, limit: limit, next: next)
    }
}
