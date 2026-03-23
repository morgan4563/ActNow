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

    /// 스트리밍 URL 상대 경로("/videos/stream/...")를 절대 URL로 변환
    /// - HLS .m3u8 URL에 토큰이 이미 포함되어 있어 별도 인증 헤더 불필요
    /// - 이미지와 동일하게 /v1 prefix 필요
    var absoluteStreamURL: String {
        hasPrefix("http") ? self : BaseURL.activityURL + "/v1" + self
    }
}
