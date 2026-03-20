//
//  ReviewDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - POST /v1/activities/{activity_id}/reviews/files (리뷰 파일 업로드)

struct ReviewImageResponseDTO: Decodable {
    let review_image_urls: [String]
}

// MARK: - POST /v1/activities/{activity_id}/reviews (리뷰 작성)

struct ReviewCreateRequestDTO: Encodable {
    let content: String
    let rating: Int
    let review_image_urls: [String]?
    let order_code: String
}

// MARK: - PUT /v1/activities/{activity_id}/reviews/{review_id} (리뷰 수정)

struct ReviewUpdateRequestDTO: Encodable {
    let content: String?
    let rating: Int?
    let review_image_urls: [String]?
}

// MARK: - GET /v1/activities/{activity_id}/reviews (리뷰 목록 조회)

/// 리뷰 목록용 응답 DTO (유저 리뷰 통계 포함)
struct ReviewResponseDTO: Decodable {
    let review_id: String
    let content: String
    let rating: Int
    let review_image_urls: [String]
    let reservation_item_name: String
    let reservation_item_time: String
    let creator: UserInfoResponseDTO
    let user_total_review_count: Int
    let user_total_rating: Double
    let createdAt: String
    let updatedAt: String

    func toDomain() -> ReviewSummary {
        ReviewSummary(
            id: review_id,
            content: content,
            rating: rating,
            reviewImageUrls: review_image_urls.map { $0.absoluteImageURL },
            reservationItemName: reservation_item_name,
            reservationItemTime: reservation_item_time,
            creator: creator.toDomain(),
            userTotalReviewCount: user_total_review_count,
            userTotalRating: user_total_rating,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

struct ReviewListResponseDTO: Decodable {
    let data: [ReviewResponseDTO]
    let next_cursor: String

    func toDomain() -> ReviewSummaryList {
        ReviewSummaryList(
            data: data.map { $0.toDomain() },
            nextCursor: next_cursor
        )
    }
}

// MARK: - GET /v1/activities/{activity_id}/reviews/reviews-ratings (별점별 리뷰 개수)

struct ReviewRatingResponseDTO: Decodable {
    let rating: Int
    let count: Int
}

struct ReviewRatingListResponseDTO: Decodable {
    let data: [ReviewRatingResponseDTO]
}
