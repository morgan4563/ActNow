//
//  ActivityDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - 공통 하위 DTO

struct ActivityGeolocationResponseDTO: Decodable {
    let longitude: Double
    let latitude: Double

    func toDomain() -> ActivityGeolocation {
        ActivityGeolocation(longitude: longitude, latitude: latitude)
    }
}

struct ActivityPriceResponseDTO: Decodable {
    let original: Double
    let `final`: Double

    func toDomain() -> ActivityPrice {
        ActivityPrice(original: original, final: `final`)
    }
}

struct ActivityRestrictionsResponseDTO: Decodable {
    let min_height: Double
    let min_age: Double
    let max_participants: Double

    func toDomain() -> ActivityRestrictions {
        ActivityRestrictions(
            minHeight: min_height,
            minAge: min_age,
            maxParticipants: max_participants
        )
    }
}

struct ActivityScheduleItemResponseDTO: Decodable {
    let duration: String?
    let description: String?

    func toDomain() -> ActivityScheduleItem {
        ActivityScheduleItem(duration: duration, description: description)
    }
}

struct ActivityReservationTimeResponseDTO: Decodable {
    let time: String?
    let is_reserved: Bool?

    func toDomain() -> ActivityReservationTime {
        ActivityReservationTime(time: time, isReserved: is_reserved)
    }
}

struct ActivityReservationItemResponseDTO: Decodable {
    let item_name: String
    let times: [ActivityReservationTimeResponseDTO]

    func toDomain() -> ActivityReservationItem {
        ActivityReservationItem(
            itemName: item_name,
            times: times.map { $0.toDomain() }
        )
    }
}

/// UserInfoResponseDTO (creator 등에서 공통 사용)
struct UserInfoResponseDTO: Decodable {
    let user_id: String
    let nick: String
    let profileImage: String?
    let introduction: String?

    func toDomain() -> UserSummary {
        UserSummary(
            id: user_id,
            nick: nick,
            profileImage: profileImage?.absoluteImageURL,
            introduction: introduction
        )
    }
}

// MARK: - GET /v1/activities (목록)

struct ActivitySummaryResponseDTO: Decodable {
    let activity_id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocationResponseDTO
    let price: ActivityPriceResponseDTO
    let tags: [String]
    let point_reward: Double?
    let is_advertisement: Bool
    let is_keep: Bool
    let keep_count: Int

    func toDomain() -> ActivitySummary {
        ActivitySummary(
            id: activity_id,
            title: title,
            country: country,
            category: category,
            thumbnails: thumbnails.map { $0.absoluteImageURL },
            geolocation: geolocation.toDomain(),
            price: price.toDomain(),
            tags: tags,
            pointReward: point_reward,
            isAdvertisement: is_advertisement,
            isKeep: is_keep,
            keepCount: keep_count
        )
    }
}

struct ActivitySummaryListResponseDTO: Decodable {
    let data: [ActivitySummaryResponseDTO]
    let next_cursor: String

    func toDomain() -> ActivitySummaryList {
        ActivitySummaryList(
            data: data.map { $0.toDomain() },
            nextCursor: next_cursor
        )
    }
}

// MARK: - GET /v1/activities/search, /v1/activities/new (커서 없는 목록)

struct ActivityDataListResponseDTO: Decodable {
    let data: [ActivitySummaryResponseDTO]
}

// MARK: - GET /v1/activities/{activity_id} (상세)

struct ActivityDetailResponseDTO: Decodable {
    let activity_id: String
    let title: String?
    let country: String?
    let category: String?
    let thumbnails: [String]
    let geolocation: ActivityGeolocationResponseDTO
    let start_date: String?
    let end_date: String?
    let price: ActivityPriceResponseDTO
    let tags: [String]
    let point_reward: Double?
    let restrictions: ActivityRestrictionsResponseDTO
    let description: String?
    let is_advertisement: Bool
    let is_keep: Bool
    let keep_count: Int
    let total_order_count: Int
    let schedule: [ActivityScheduleItemResponseDTO]?
    let reservation_list: [ActivityReservationItemResponseDTO]
    let creator: UserInfoResponseDTO
    let createdAt: String
    let updatedAt: String

    func toDomain() -> ActivityDetail {
        ActivityDetail(
            id: activity_id,
            title: title,
            country: country,
            category: category,
            thumbnails: thumbnails.map { $0.absoluteImageURL },
            geolocation: geolocation.toDomain(),
            startDate: start_date,
            endDate: end_date,
            price: price.toDomain(),
            tags: tags,
            pointReward: point_reward,
            restrictions: restrictions.toDomain(),
            description: description,
            isAdvertisement: is_advertisement,
            isKeep: is_keep,
            keepCount: keep_count,
            totalOrderCount: total_order_count,
            schedule: schedule?.map { $0.toDomain() } ?? [],
            reservationList: reservation_list.map { $0.toDomain() },
            creator: creator.toDomain(),
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - POST /v1/activities/{activity_id}/keep

struct ActivityKeepRequestBody: Encodable {
    let keep_status: Bool
}

struct ActivityKeepResponseDTO: Decodable {
    let keep_status: Bool
}

// MARK: - POST /v1/activities/files (Admin)

struct ActivityFileResponseDTO: Decodable {
    let thumbnails: [String]
}

// MARK: - GET /v1/activities/reviews/users/{user_id} (유저가 작성한 리뷰 목록)

struct UserReviewResponseDTO: Decodable {
    let review_id: String
    let content: String
    let rating: Int
    let activity: ActivitySummaryPostResponseDTO
    let review_image_urls: [String]
    let reservation_item_name: String
    let reservation_item_time: String
    let creator: UserInfoResponseDTO
    let createdAt: String
    let updatedAt: String

    func toDomain() -> UserReview {
        UserReview(
            id: review_id,
            content: content,
            rating: rating,
            activity: activity.toDomain(),
            reviewImageUrls: review_image_urls.map { $0.absoluteImageURL },
            reservationItemName: reservation_item_name,
            reservationItemTime: reservation_item_time,
            creator: creator.toDomain(),
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

struct UserReviewListResponseDTO: Decodable {
    let data: [UserReviewResponseDTO]
    let next_cursor: String

    func toDomain() -> UserReviewList {
        UserReviewList(
            data: data.map { $0.toDomain() },
            nextCursor: next_cursor
        )
    }
}
