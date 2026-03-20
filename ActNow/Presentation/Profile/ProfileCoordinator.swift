//
//  ProfileCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

@Observable
final class ProfileCoordinator {
    var path             = NavigationPath()
    let profileViewModel = ProfileViewModel()
}

struct ProfileCoordinatorView: View {

    @State private var coordinator = ProfileCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ProfileView(viewModel: coordinator.profileViewModel)
        }
        .environment(coordinator)
    }
}
