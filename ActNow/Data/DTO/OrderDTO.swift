//
//  OrderDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - 공통 하위 DTO

/// 주문용 액티비티 요약 (is_keep/keep_count 없이 id 사용)
struct ActivitySummaryOrderResponseDTO: Decodable {
    let id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocationResponseDTO
    let price: ActivityPriceResponseDTO
    let tags: [String]
    let point_reward: Double?

    func toDomain() -> OrderActivitySummary {
        OrderActivitySummary(
            id: id,
            title: title,
            country: country,
            category: category,
            thumbnails: thumbnails,
            geolocation: geolocation.toDomain(),
            price: price.toDomain(),
            tags: tags,
            pointReward: point_reward
        )
    }
}

// MARK: - POST /v1/orders (주문 생성)

struct OrderCreateRequestDTO: Encodable {
    let activity_id: String
    let reservation_item_name: String
    let reservation_item_time: String
    let participant_count: Int
    let total_price: Int
}

struct OrderCreateResponseDTO: Decodable {
    let order_id: String
    let order_code: String
    let total_price: Int
    let createdAt: String
    let updatedAt: String

    func toDomain() -> OrderCreateResult {
        OrderCreateResult(
            orderId: order_id,
            orderCode: order_code,
            totalPrice: total_price,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - GET /v1/orders (주문 내역 조회)

struct OrderReviewInfoDTO: Decodable {
    let review_id: String?

    func toDomain() -> OrderReviewInfo {
        OrderReviewInfo(reviewId: review_id)
    }
}

struct OrderResponseReviewDTO: Decodable {
    let order_id: String
    let order_code: String
    let total_price: Int
    let review: OrderReviewInfoDTO?
    let reservation_item_name: String
    let reservation_item_time: String
    let participant_count: Int
    let activity: ActivitySummaryOrderResponseDTO
    let paidAt: String
    let createdAt: String
    let updatedAt: String

    func toDomain() -> Order {
        Order(
            id: order_id,
            orderCode: order_code,
            totalPrice: total_price,
            review: review?.toDomain(),
            reservationItemName: reservation_item_name,
            reservationItemTime: reservation_item_time,
            participantCount: participant_count,
            activity: activity.toDomain(),
            paidAt: paidAt,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

struct OrderListResponseDTO: Decodable {
    let data: [OrderResponseReviewDTO]
}

// MARK: - 결제 검증 응답 내 주문 정보

struct OrderResponseDTO: Decodable {
    let order_id: String
    let order_code: String
    let total_price: Int
    let reservation_item_name: String
    let reservation_item_time: String
    let participant_count: Int
    let activity: ActivitySummaryOrderResponseDTO
    let paidAt: String
    let createdAt: String
    let updatedAt: String

    func toDomain() -> OrderDetail {
        OrderDetail(
            orderId: order_id,
            orderCode: order_code,
            totalPrice: total_price,
            reservationItemName: reservation_item_name,
            reservationItemTime: reservation_item_time,
            participantCount: participant_count,
            activity: activity.toDomain(),
            paidAt: paidAt,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
