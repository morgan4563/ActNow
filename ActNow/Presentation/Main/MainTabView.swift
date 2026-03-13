//
//  MainTabView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

struct MainTabView: View {

    @State private var coordinator = MainCoordinator()

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {

            HomeCoordinatorView(coordinator: coordinator.homeCoordinator)
                .tabItem { Label(MainTab.home.title, systemImage: MainTab.home.icon) }
                .tag(MainTab.home)

            // TODO: - SearchCoordinatorView
            Text("검색")
                .tabItem { Label(MainTab.search.title, systemImage: MainTab.search.icon) }
                .tag(MainTab.search)

            // TODO: - KeepCoordinatorView
            Text("찜")
                .tabItem { Label(MainTab.keep.title, systemImage: MainTab.keep.icon) }
                .tag(MainTab.keep)

            // TODO: - ProfileCoordinatorView
            Text("프로필")
                .tabItem { Label(MainTab.profile.title, systemImage: MainTab.profile.icon) }
                .tag(MainTab.profile)
        }
        .tint(Color.blackSeafoam)
    }
}

#Preview {
    MainTabView()
}
