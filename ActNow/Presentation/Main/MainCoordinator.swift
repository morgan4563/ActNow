//
//  MainCoordinator.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI
import Observation

// MARK: - Tab

enum MainTab: Int, Hashable, CaseIterable {
    case home
    case keep
    case profile
    case settings

    var title: String {
        switch self {
        case .home:     return "홈"
        case .keep:     return "찜"
        case .profile:  return "프로필"
        case .settings: return "설정"
        }
    }

    var icon: String {
        switch self {
        case .home:     return "house.fill"
        case .keep:     return "heart.fill"
        case .profile:  return "person.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

// MARK: - Coordinator

@Observable
final class MainCoordinator {

    var selectedTab: MainTab = .home

    private(set) var homeCoordinator = HomeCoordinator()
    // TODO: - KeepCoordinator 추가
}

// MARK: - CoordinatorView

struct MainCoordinatorView: View {

    @State private var coordinator = MainCoordinator()

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {

            HomeCoordinatorView(coordinator: coordinator.homeCoordinator)
                .tabItem { Label(MainTab.home.title, systemImage: MainTab.home.icon) }
                .tag(MainTab.home)

            // TODO: - KeepCoordinatorView
            Text("찜")
                .tabItem { Label(MainTab.keep.title, systemImage: MainTab.keep.icon) }
                .tag(MainTab.keep)

            ProfileCoordinatorView()
                .tabItem { Label(MainTab.profile.title, systemImage: MainTab.profile.icon) }
                .tag(MainTab.profile)

            SettingsCoordinatorView()
                .tabItem { Label(MainTab.settings.title, systemImage: MainTab.settings.icon) }
                .tag(MainTab.settings)
        }
        .tint(Color.blackSeafoam)
        .environment(coordinator)
    }
}

#Preview {
    MainCoordinatorView()
}
