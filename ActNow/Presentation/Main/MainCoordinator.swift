//
//  MainCoordinator.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import Foundation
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
