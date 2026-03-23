//
//  ChatConstants.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import Foundation

enum ChatConstants {
    /// 이미지만 전송 시 content 필드에 넣는 플레이스홀더
    /// 서버가 빈 문자열을 허용하지 않아 사용하는 센티넬 값
    /// 클라이언트에서 이 값이면 텍스트 없는 것으로 처리
    static let fileOnlyPlaceholder = "$$FILE_ONLY_MESSAGE$$"
}
