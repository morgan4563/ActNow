//
//  Banner.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

/// 배너 페이로드
struct BannerPayload {
    let type: String
    let value: String
}

/// 배너
struct Banner {
    let name: String
    let imageUrl: String
    let payload: BannerPayload
}
