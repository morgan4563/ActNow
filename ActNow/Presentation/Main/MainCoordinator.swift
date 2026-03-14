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
    case search
    case keep
    case profile

    var title: String {
        switch self {
        case .home:    return "홈"
        case .search:  return "검색"
        case .keep:    return "찜"
        case .profile: return "프로필"
        }
    }

    var icon: String {
        switch self {
        case .home:    return "house.fill"
        case .search:  return "magnifyingglass"
        case .keep:    return "heart.fill"
        case .profile: return "person.fill"
        }
    }
}

// MARK: - Coordinator

@Observable
final class MainCoordinator {

    var selectedTab: MainTab = .home

    private(set) var homeCoordinator = HomeCoordinator()
    // TODO: - SearchCoordinator 추가
    // TODO: - KeepCoordinator 추가
    // TODO: - ProfileCoordinator 추가
}

// MARK: - CoordinatorView

struct MainCoordinatorView: View {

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
        .environment(coordinator)
    }
}

#Preview {
    MainCoordinatorView()
}
