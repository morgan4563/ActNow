//
//  AuthImageModifier.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import Foundation
import Kingfisher

/// Kingfisher 이미지 요청에 인증 헤더를 주입하는 공용 modifier
/// - 서버는 이미지 조회 시에도 Authorization + SeSACKey 헤더를 요구
/// - 요청 시점에 클로저가 실행되므로 토큰 갱신 후에도 항상 최신 토큰 사용
let authImageModifier = AnyModifier { request in
    var r = request
    if let token = TokenStorage.shared.accessToken {
        r.setValue(token, forHTTPHeaderField: APIConstants.Header.authorization)
    }
    r.setValue(SecretKey.SecretAPIKey, forHTTPHeaderField: APIConstants.Header.sesacKey)
    return r
}
