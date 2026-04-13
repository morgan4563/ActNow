//
//  SearchActivitiesUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol SearchActivitiesUseCase {
    func execute(title: String?) -> Single<[ActivitySummary]>
}

final class DefaultSearchActivitiesUseCase: SearchActivitiesUseCase {

    private let activityRepository: ActivityRepository

    init(activityRepository: ActivityRepository = DefaultActivityRepository()) {
        self.activityRepository = activityRepository
    }

    func execute(title: String?) -> Single<[ActivitySummary]> {
        activityRepository.search(title: title)
    }
}
