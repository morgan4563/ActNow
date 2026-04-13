//
//  ProfileCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

// MARK: - Destination

enum ProfileDestination: Hashable {
    case settings
}

// MARK: - Coordinator

@Observable
final class ProfileCoordinator {
    var path             = NavigationPath()
    let profileViewModel: ProfileViewModel

    init() {
        profileViewModel = AppDIContainer.shared.makeProfileViewModel()
    }

    func pushSettings() {
        path.append(ProfileDestination.settings)
    }
}

// MARK: - CoordinatorView

struct ProfileCoordinatorView: View {

    @State private var coordinator = ProfileCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ProfileView(viewModel: coordinator.profileViewModel)
                .navigationDestination(for: ProfileDestination.self) { destination in
                    switch destination {
                    case .settings:
                        SettingsView(viewModel: AppDIContainer.shared.makeSettingsViewModel())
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
