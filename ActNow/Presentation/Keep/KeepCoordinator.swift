//
//  KeepCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

// MARK: - Destination

enum KeepDestination: Hashable {
    case activityDetail(String)
    case postDetail(String)
}

// MARK: - Coordinator

@Observable
final class KeepCoordinator {
    var path          = NavigationPath()
    let keepViewModel = KeepViewModel()
}

// MARK: - CoordinatorView

struct KeepCoordinatorView: View {

    @State private var coordinator = KeepCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            KeepView(viewModel: coordinator.keepViewModel)
                .navigationDestination(for: KeepDestination.self) { destination in
                    switch destination {
                    case .activityDetail(let id):
                        ActivityDetailView(viewModel: ActivityDetailViewModel(activityId: id))
                    case .postDetail(let id):
                        PostDetailView(
                            viewModel: PostDetailViewModel(postId: id),
                            onPop: { coordinator.path.removeLast() }
                        )
                    }
                }
        }
        .environment(coordinator)
        .onChange(of: coordinator.path.count) { _, newCount in
            mainCoordinator.isTabBarHidden = newCount > 0
        }
    }

    @Environment(MainCoordinator.self) private var mainCoordinator
}
