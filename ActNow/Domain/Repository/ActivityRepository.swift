//
//  ActivityRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/activities 경로의 API
protocol ActivityRepository {
    func fetchList(country: String?, category: String?, limit: Int?, next: String?) -> Single<ActivitySummaryList>
    func fetchDetail(activityId: String) -> Single<ActivityDetail>
    func toggleKeep(activityId: String, keepStatus: Bool) -> Single<Bool>
    func fetchNewList(country: String?, category: String?) -> Single<[ActivitySummary]>
    func search(title: String?) -> Single<[ActivitySummary]>
    func fetchMyKeeps(country: String?, category: String?, limit: Int?, next: String?) -> Single<ActivitySummaryList>
    func fetchUserReviews(userId: String, country: String?, category: String?, next: String?, limit: Int?) -> Single<UserReviewList>
}
