//
//  PushRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

/// /v1/notifications 경로의 API
protocol PushRepository {
    func sendPush(userId: String, title: String, subtitle: String?, body: String) -> Single<Void>
}

final class DefaultPushRepository: PushRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/notifications/push

    func sendPush(
        userId: String,
        title: String,
        subtitle: String?,
        body: String
    ) -> Single<Void> {
        let dto = PushNotificationRequestDTO(
            user_id: userId,
            title: title,
            subtitle: subtitle,
            body: body
        )
        return apiClient.requestWithEmptyResponse(PushRouter.sendPush(body: dto))
    }
}
