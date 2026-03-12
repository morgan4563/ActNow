//
//  Comment.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 댓글/대댓글 작성·수정 후 반환되는 엔티티
struct Comment: Identifiable {
    let id: String
    let content: String
    let createdAt: String
    let creator: UserSummary
}
