//
//  ProfileCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

@Observable
final class ProfileCoordinator {
    var path = NavigationPath()
}

struct ProfileCoordinatorView: View {

    @State private var coordinator = ProfileCoordinator()
    @State private var viewModel   = ProfileViewModel()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ProfileView(viewModel: viewModel)
        }
        .environment(coordinator)
    }
}
