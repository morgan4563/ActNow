//
//  Order.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 주문용 액티비티 요약 (is_keep/keep_count 없음)
struct OrderActivitySummary: Identifiable {
    let id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocation
    let price: ActivityPrice
    let tags: [String]
    let pointReward: Double?
}

/// 주문 생성 결과
struct OrderCreateResult {
    let orderId: String
    let orderCode: String
    let totalPrice: Int
    let createdAt: String
    let updatedAt: String
}

/// 주문 내역 (리뷰 포함)
struct Order: Identifiable {
    let id: String
    let orderCode: String
    let totalPrice: Int
    let review: OrderReviewInfo?
    let reservationItemName: String
    let reservationItemTime: String
    let participantCount: Int
    let activity: OrderActivitySummary
    let paidAt: String
    let createdAt: String
    let updatedAt: String
}

/// 주문 내 리뷰 정보 (간략)
struct OrderReviewInfo {
    let reviewId: String?
}

/// 주문 상세 (결제 검증 응답용)
struct OrderDetail {
    let orderId: String
    let orderCode: String
    let totalPrice: Int
    let reservationItemName: String
    let reservationItemTime: String
    let participantCount: Int
    let activity: OrderActivitySummary
    let paidAt: String
    let createdAt: String
    let updatedAt: String
}
