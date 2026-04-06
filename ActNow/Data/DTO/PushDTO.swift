//
//  PushDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - POST /v1/notifications/push (푸시 알림 전송 테스트)

struct PushNotificationRequestDTO: Encodable {
    let user_id: String
    let title: String
    let subtitle: String?
    let body: String
    let chatRoomId: String?
}
