//
//  SettingsViewModel.swift
//  ActNow
//

import Foundation
import RxSwift

@Observable
final class SettingsViewModel {

    private(set) var isLoading = false
    var errorMessage: String?

    private let disposeBag        = DisposeBag()
    private let userRepository: UserRepository

    init(userRepository: UserRepository = DefaultUserRepository()) {
        self.userRepository = userRepository
    }

    func logout() {
        // 1. 서버에서 FCM 디바이스 토큰 제거 (fire-and-forget)
        //    → 로그아웃 후 이 기기에 이 계정의 푸시가 오지 않도록 처리
        userRepository.updateDeviceToken("")
            .subscribe()
            .disposed(by: disposeBag)

        // 2. 토큰 즉시 초기화 — API 성공 여부와 무관하게 로컬 상태 먼저 정리
        TokenStorage.shared.clearAll()

        // 3. AppCoordinator → isLoggedIn = false → 로그인 화면 전환
        NotificationCenter.default.post(name: .refreshTokenExpired, object: nil)

        // 4. 서버 로그아웃 API (fire-and-forget — 실패해도 UX에 영향 없음)
        userRepository.logout()
            .subscribe()
            .disposed(by: disposeBag)
    }
}
