//
//  String+ImageURL.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import Foundation

extension String {
    /// 서버 응답의 상대 경로("/data/...")를 절대 URL로 변환
    /// - 서버는 /data/... 경로 파일을 /v1/data/... 로 서빙
    /// - 이미 "http"로 시작하는 경우 그대로 반환
    var absoluteImageURL: String {
        hasPrefix("http") ? self : BaseURL.activityURL + "/v1" + self
    }
}
