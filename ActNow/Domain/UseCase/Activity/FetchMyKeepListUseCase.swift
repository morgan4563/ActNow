//
//  FetchMyKeepListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchMyKeepListUseCase {
    func execute(country: String?, category: String?, limit: Int?, next: String?) -> Single<ActivitySummaryList>
}

final class DefaultFetchMyKeepListUseCase: FetchMyKeepListUseCase {

    private let activityRepository: ActivityRepository

    init(activityRepository: ActivityRepository = DefaultActivityRepository()) {
        self.activityRepository = activityRepository
    }

    func execute(country: String?, category: String?, limit: Int?, next: String?) -> Single<ActivitySummaryList> {
        activityRepository.fetchMyKeeps(country: country, category: category, limit: limit, next: next)
    }
}
