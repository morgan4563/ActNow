//
//  User.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 유저 도메인 엔티티 (프로필 조회/수정 응답)
struct User: Identifiable {
    let id: String
    let email: String
    let nick: String
    let profileImage: String?
    let phoneNum: String?
    let introduction: String?
}

/// 유저 요약 정보 (검색, 게시글/채팅 내 creator 등에서 사용)
struct UserSummary: Identifiable {
    let id: String
    let nick: String
    let profileImage: String?
    let introduction: String?
}
