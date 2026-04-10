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
}

// MARK: - Coordinator

@Observable
final class MainCoordinator {

    var selectedTab: MainTab = .home
    var isTabBarHidden: Bool = false

    private(set) var homeCoordinator = HomeCoordinator()
}

// MARK: - CoordinatorView

struct MainCoordinatorView: View {

    @State private var coordinator = MainCoordinator()

    var body: some View {
        tabContent
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !coordinator.isTabBarHidden {
                    customTabBar
                }
            }
            .environment(coordinator)
    }

    // MARK: - 탭 콘텐츠

    @ViewBuilder
    private var tabContent: some View {
        switch coordinator.selectedTab {
        case .home:
            HomeCoordinatorView(coordinator: coordinator.homeCoordinator)
        case .video:
            VideoCoordinatorView()
        case .chat:
            ChatListCoordinatorView()
        case .keep:
            KeepCoordinatorView()
        case .profile:
            ProfileCoordinatorView()
        }
    }

    // MARK: - 커스텀 탭바

    private var isVideoTab: Bool { coordinator.selectedTab == .video }

    private var customTabBar: some View {
        HStack(spacing: 0) {
            ForEach(MainTab.allCases, id: \.self) { tab in
                tabBarButton(tab: tab)
            }
        }
        .padding(.horizontal, 4)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(
            UnevenRoundedRectangle(
                topLeadingRadius: isVideoTab ? 0 : 20,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: isVideoTab ? 0 : 20
            )
            .fill(isVideoTab ? Color.black : Color.gray0)
            .shadow(color: isVideoTab ? .clear : .black.opacity(0.08), radius: 12, x: 0, y: -4)
            .ignoresSafeArea(edges: .bottom)
        )
    }

    private func tabBarButton(tab: MainTab) -> some View {
        let isSelected = coordinator.selectedTab == tab

        return Button {
            coordinator.selectedTab = tab
        } label: {
            tabIcon(tab: tab, isSelected: isSelected)
                .frame(width: 28, height: 28)
                .frame(maxWidth: .infinity)
        }
    }

    private func iconColor(isSelected: Bool) -> Color {
        if isVideoTab {
            return isSelected ? .white : .white.opacity(0.45)
        }
        return isSelected ? Color.gray90 : Color.gray45
    }

    @ViewBuilder
    private func tabIcon(tab: MainTab, isSelected: Bool) -> some View {
        switch tab {
        case .home:
            Image(isSelected ? .homeFill : .homeEmpty)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 26, height: 26)
                .foregroundStyle(iconColor(isSelected: isSelected))

        case .video:
            Image(systemName: isSelected ? "play.square.fill" : "play.square")
                .font(.system(size: 22, weight: .medium))
                .offset(y: 0.15)
                .foregroundStyle(iconColor(isSelected: isSelected))

        case .chat:
            Image(systemName: isSelected ? "bubble.left.fill" : "bubble.left")
                .font(.system(size: 19, weight: .semibold))
                .offset(y: 0.25)
                .foregroundStyle(iconColor(isSelected: isSelected))

        case .keep:
            Image(isSelected ? .likeFill : .likeEmpty)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .offset(y: -0.1)
                .foregroundStyle(iconColor(isSelected: isSelected))

        case .profile:
            Image(isSelected ? .profileFill : .profileEmpty)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 27, height: 27)
                .foregroundStyle(iconColor(isSelected: isSelected))
        }
    }
}

#Preview {
    MainCoordinatorView()
}
