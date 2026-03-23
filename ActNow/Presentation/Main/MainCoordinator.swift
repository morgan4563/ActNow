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
    case video
    case chat
    case keep
    case profile

    var title: String {
        switch self {
        case .home:     return "홈"
        case .video:    return "쇼츠"
        case .chat:     return "채팅"
        case .keep:     return "찜"
        case .profile:  return "프로필"
        }
    }

    var icon: String {
        switch self {
        case .home:     return "house.fill"
        case .video:    return "play.square"
        case .chat:     return "bubble.left"
        case .keep:     return "heart.fill"
        case .profile:  return "person.fill"
        }
    }
}

// MARK: - Coordinator

@Observable
final class MainCoordinator {

    var selectedTab: MainTab = .home

    private(set) var homeCoordinator = HomeCoordinator()
}

// MARK: - CoordinatorView

struct MainCoordinatorView: View {

    @State private var coordinator = MainCoordinator()

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {

            HomeCoordinatorView(coordinator: coordinator.homeCoordinator)
                .tabItem { Label(MainTab.home.title, systemImage: MainTab.home.icon) }
                .tag(MainTab.home)

            VideoCoordinatorView()
                .tabItem { Label(MainTab.video.title, systemImage: MainTab.video.icon) }
                .tag(MainTab.video)

            ChatListCoordinatorView()
                .tabItem { Label(MainTab.chat.title, systemImage: MainTab.chat.icon) }
                .tag(MainTab.chat)

            KeepCoordinatorView()
                .tabItem { Label(MainTab.keep.title, systemImage: MainTab.keep.icon) }
                .tag(MainTab.keep)

            ProfileCoordinatorView()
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
