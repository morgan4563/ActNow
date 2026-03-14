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
    case activityDetail(String) // activityId
}

// MARK: - Coordinator

@Observable
final class HomeCoordinator {

    var path = NavigationPath()

    /// Coordinator가 ViewModel을 소유 — body 재렌더링 시 재생성 방지
    let homeViewModel = HomeViewModel()

    /// activityId별 ViewModel 캐시 — push/pop 시 재생성 방지
    private var activityDetailCache: [String: ActivityDetailViewModel] = [:]

    func activityDetailViewModel(for activityId: String) -> ActivityDetailViewModel {
        if let cached = activityDetailCache[activityId] { return cached }
        let vm = ActivityDetailViewModel(activityId: activityId)
        activityDetailCache[activityId] = vm
        return vm
    }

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
                .navigationDestination(for: HomeDestination.self) { destination in
                    switch destination {
                    case .activityDetail(let activityId):
                        ActivityDetailView(viewModel: coordinator.activityDetailViewModel(for: activityId))
                    }
                }
        }
        .environment(coordinator)
    }
}
