//
//  Review.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 유저 리뷰 (유저가 작성한 리뷰 목록 조회용)
struct UserReview: Identifiable {
    let id: String
    let content: String
    let rating: Int
    let activity: PostActivitySummary
    let reviewImageUrls: [String]
    let reservationItemName: String
    let reservationItemTime: String
    let creator: UserSummary
    let createdAt: String
    let updatedAt: String
}

/// 유저 리뷰 목록 + 커서 페이지네이션
struct UserReviewList {
    let data: [UserReview]
    let nextCursor: String
}

/// 액티비티 리뷰 목록 아이템 (작성자 통계 포함)
struct ReviewSummary: Identifiable {
    let id: String
    let content: String
    let rating: Int
    let reviewImageUrls: [String]
    let reservationItemName: String
    let reservationItemTime: String
    let creator: UserSummary
    let userTotalReviewCount: Int
    let userTotalRating: Double
    let createdAt: String
    let updatedAt: String
}

/// 액티비티 리뷰 목록 + 커서 페이지네이션
struct ReviewSummaryList {
    let data: [ReviewSummary]
    let nextCursor: String
}

/// 별점별 리뷰 개수
struct ReviewRating {
    let rating: Int
    let count: Int
}
