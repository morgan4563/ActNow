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
    case activityDetail(String)                          // activityId
    case activityList(Country, ActivityCategory?)        // 목록 화면
    case search                                          // 검색 화면
}

// MARK: - Coordinator

@Observable
final class HomeCoordinator {

    var path = NavigationPath()

    /// Coordinator가 ViewModel을 소유 — body 재렌더링 시 재생성 방지
    let homeViewModel   = HomeViewModel()
    let searchViewModel = SearchViewModel()

    /// activityId별 ViewModel 캐시 — push/pop 시 재생성 방지
    private var activityDetailCache: [String: ActivityDetailViewModel] = [:]

    /// (country + category)별 ActivityListViewModel 캐시
    private var activityListCache: [String: ActivityListViewModel] = [:]

    func activityDetailViewModel(for activityId: String) -> ActivityDetailViewModel {
        if let cached = activityDetailCache[activityId] { return cached }
        let vm = ActivityDetailViewModel(activityId: activityId)
        activityDetailCache[activityId] = vm
        return vm
    }

    func activityListViewModel(for country: Country, category: ActivityCategory?) -> ActivityListViewModel {
        let key = "\(country.rawValue)_\(category?.rawValue ?? "all")"
        if let cached = activityListCache[key] { return cached }
        let vm = ActivityListViewModel(country: country, category: category)
        activityListCache[key] = vm
        return vm
    }

    func pushActivityList(country: Country, category: ActivityCategory?) {
        path.append(HomeDestination.activityList(country, category))
    }

    func pushSearch() {
        path.append(HomeDestination.search)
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
                    case .activityList(let country, let category):
                        ActivityListView(viewModel: coordinator.activityListViewModel(for: country, category: category))
                    case .search:
                        SearchView(viewModel: coordinator.searchViewModel)
                    }
                }
        }
        .environment(coordinator)
    }
}
