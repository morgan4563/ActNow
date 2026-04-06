//
//  PushRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/notifications 경로의 API
protocol PushRepository {
    func sendPush(userId: String, title: String, subtitle: String?, body: String, chatRoomId: String?) -> Single<Void>
}
