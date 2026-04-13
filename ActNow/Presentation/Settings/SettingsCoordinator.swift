//
//  SettingsCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

@Observable
final class SettingsCoordinator {
    var path             = NavigationPath()
    let settingsViewModel: SettingsViewModel

    init() {
        settingsViewModel = AppDIContainer.shared.makeSettingsViewModel()
    }
}

struct SettingsCoordinatorView: View {

    @State private var coordinator = SettingsCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            SettingsView(viewModel: coordinator.settingsViewModel)
        }
        .environment(coordinator)
    }
}
