//
//  SettingsCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

@Observable
final class SettingsCoordinator {
    var path = NavigationPath()
}

struct SettingsCoordinatorView: View {

    @State private var coordinator = SettingsCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            SettingsView()
        }
        .environment(coordinator)
    }
}
