//
//  FetchActivityDetailUseCase.swift
//  ActNow
//
//  Created by hyunMac on 3/13/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

protocol FetchActivityDetailUseCase {
    func execute(activityId: String) -> Single<ActivityDetail>
}

// MARK: - Implementation

final class DefaultFetchActivityDetailUseCase: FetchActivityDetailUseCase {

    private let activityRepository: ActivityRepository

    init(activityRepository: ActivityRepository = DefaultActivityRepository()) {
        self.activityRepository = activityRepository
    }

    func execute(activityId: String) -> Single<ActivityDetail> {
        activityRepository.fetchDetail(activityId: activityId)
    }
}
