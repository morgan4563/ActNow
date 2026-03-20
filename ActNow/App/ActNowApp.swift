//
//  ActNowApp.swift
//  ActNow
//
//  Created by hyunMac on 3/9/26.
//

import SwiftUI
import iamport_ios

@main
struct ActNowApp: App {

    @State private var appCoordinator = AppCoordinator()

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
            // 카카오페이 토스 등 외부 앱 복귀 시 iamport V1에 URL 전달 (필수)
            .onOpenURL { url in
                Iamport.shared.receivedURL(url)
            }
        }
    }
}
