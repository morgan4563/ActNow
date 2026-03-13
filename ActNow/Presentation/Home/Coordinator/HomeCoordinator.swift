//
//  HomeCoordinator.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI
import Observation

// MARK: - Destination

enum HomeDestination: Hashable {
    // TODO: - 액티비티 상세, 포스트 상세 등 추가
}

// MARK: - Coordinator

@Observable
final class HomeCoordinator {

    var path = NavigationPath()

    /// Coordinator가 ViewModel을 소유 — body 재렌더링 시 재생성 방지
    let homeViewModel = HomeViewModel()

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}

// MARK: - CoordinatorView

struct HomeCoordinatorView: View {

    @Bindable var coordinator: HomeCoordinator

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView(viewModel: coordinator.homeViewModel)
            // TODO: - .navigationDestination(for: HomeDestination.self) case 추가 후 연결
        }
        .environment(coordinator)
    }
}
