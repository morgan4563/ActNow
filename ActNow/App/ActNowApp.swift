//
//  ActNowApp.swift
//  ActNow
//
//  Created by hyunMac on 3/9/26.
//

import SwiftUI

@main
struct ActNowApp: App {

    @State private var appCoordinator = AppCoordinator()

    var body: some Scene {
        WindowGroup {
            Group {
                if appCoordinator.isLoggedIn {
                    // TODO: MainTabView()
                    Text("메인 탭")
                } else {
                    AuthCoordinatorView(appCoordinator: appCoordinator)
                }
            }
            .environment(appCoordinator)
        }
    }
}
