//
//  LogoutUseCase.swift
//  ActNow
//
//  서버 FCM 토큰 제거 + 서버 로그아웃 API 호출을 담당.
//  TokenStorage.clearAll() / NotificationCenter 발송은 호출부(SettingsViewModel)에서 처리.
//

import Foundation
import RxSwift

protocol LogoutUseCase {
    /// FCM 디바이스 토큰을 빈 문자열로 갱신 (fire-and-forget용)
    func clearDeviceToken() -> Single<Void>
    /// 서버 로그아웃 API (fire-and-forget용)
    func executeServerLogout() -> Single<Void>
}

final class DefaultLogoutUseCase: LogoutUseCase {

    private let userRepository: UserRepository

    init(userRepository: UserRepository = DefaultUserRepository()) {
        self.userRepository = userRepository
    }

    func clearDeviceToken() -> Single<Void> {
        userRepository.updateDeviceToken("")
    }

    func executeServerLogout() -> Single<Void> {
        userRepository.logout()
    }
}
