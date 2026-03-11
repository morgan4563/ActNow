//
//  AppCoordinator.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Observation
import RxSwift
import RxCocoa

/// 앱 최상위 Coordinator
/// - 로그인 여부에 따라 Auth 흐름 / 메인 탭 분기
/// - refreshTokenExpired 알림 수신 시 자동으로 로그인 화면 복귀
@Observable
final class AppCoordinator {

    private(set) var isLoggedIn: Bool

    private let disposeBag = DisposeBag()

    init() {
        isLoggedIn = TokenStorage.shared.accessToken != nil
        observeTokenExpiry()
    }

    // MARK: - 흐름 전환

    func didLogin() {
        isLoggedIn = true
    }

    func didLogout() {
        TokenStorage.shared.clearAll()
        isLoggedIn = false
    }

    // MARK: - 토큰 만료 감지

    private func observeTokenExpiry() {
        NotificationCenter.default.rx
            .notification(.refreshTokenExpired)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] _ in
                self?.isLoggedIn = false
            })
            .disposed(by: disposeBag)
    }
}
