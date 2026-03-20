//
//  Activity.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 액티비티 위치 정보
struct ActivityGeolocation {
    let longitude: Double
    let latitude: Double
}

/// 액티비티 가격 정보
struct ActivityPrice {
    let original: Double
    let final: Double
}

/// 액티비티 제한 사항
struct ActivityRestrictions {
    let minHeight: Double
    let minAge: Double
    let maxParticipants: Double
}

/// 액티비티 일정 항목
struct ActivityScheduleItem {
    let duration: String?
    let description: String?
}

/// 예약 시간 정보
struct ActivityReservationTime {
    let time: String?
    let isReserved: Bool?
}

/// 예약 항목 (날짜별 시간대)
struct ActivityReservationItem {
    let itemName: String
    let times: [ActivityReservationTime]
}

/// 액티비티 요약 정보 (목록용)
struct ActivitySummary: Identifiable {
    let id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocation
    let price: ActivityPrice
    let tags: [String]
    let pointReward: Double?
    let isAdvertisement: Bool
    var isKeep: Bool
    var keepCount: Int
}

/// Keep 상태 변경 알림 (Detail ↔ List 동기화)
extension Notification.Name {
    /// userInfo: ["activityId": String, "isKeep": Bool, "keepCount": Int]
    static let activityKeepDidChange = Notification.Name("activityKeepDidChange")
}

/// 액티비티 상세 정보
struct ActivityDetail: Identifiable {
    let id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocation
    let startDate: String?
    let endDate: String?
    let price: ActivityPrice
    let tags: [String]
    let pointReward: Double?
    let restrictions: ActivityRestrictions
    let description: String?
    let isAdvertisement: Bool
    let isKeep: Bool
    let keepCount: Int
    let totalOrderCount: Int
    let schedule: [ActivityScheduleItem]
    let reservationList: [ActivityReservationItem]
    let creator: UserSummary
    let createdAt: String
    let updatedAt: String
}

/// 액티비티 목록 + 커서 페이지네이션
struct ActivitySummaryList {
    let data: [ActivitySummary]
    let nextCursor: String
}
