//
//  ActNowApp.swift
//  ActNow
//
//  Created by hyunMac on 3/9/26.
//

import SwiftUI
import iamport_ios
import KakaoSDKCommon
import KakaoSDKAuth

@main
struct ActNowApp: App {

    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var appCoordinator = AppCoordinator()

    init() {
        KakaoSDK.initSDK(appKey: SecretKey.kakaoNativeAppKey)
    }

    var body: some Scene {
        WindowGroup {
            Group {
                if appCoordinator.isLoggedIn {
                    MainCoordinatorView()
                        .environment(appCoordinator)
                } else {
                    AuthCoordinatorView(onLoginSuccess: { appCoordinator.didLogin() })
                }
            }
            .onOpenURL { url in
                // 카카오톡 앱에서 복귀 시 URL 처리
                if AuthApi.isKakaoTalkLoginUrl(url) {
                    _ = AuthController.handleOpenUrl(url: url)
                }
                // 카카오페이 토스 등 외부 앱 복귀 시 iamport V1에 URL 전달
                Iamport.shared.receivedURL(url)
            }
        }
    }
}
