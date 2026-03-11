//
//  AuthCoordinator.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import SwiftUI
import Observation

// MARK: - Destination

enum AuthDestination: Hashable {
    case signUp
}

// MARK: - Coordinator

@Observable
final class AuthCoordinator {

    var path = NavigationPath()

    /// Coordinator가 ViewModel을 소유 — body 재렌더링 시 재생성 방지
    let loginViewModel: LoginViewModel

    init(appCoordinator: AppCoordinator) {
        loginViewModel = LoginViewModel(
            userRepository: DefaultUserRepository(),
            onLoginSuccess: { [weak appCoordinator] in
                appCoordinator?.didLogin()
            }
        )
    }

    func pushSignUp() {
        path.append(AuthDestination.signUp)
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}

// MARK: - CoordinatorView

struct AuthCoordinatorView: View {

    @State private var coordinator: AuthCoordinator

    init(appCoordinator: AppCoordinator) {
        _coordinator = State(initialValue: AuthCoordinator(appCoordinator: appCoordinator))
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            LoginView(viewModel: coordinator.loginViewModel)
                .navigationDestination(for: AuthDestination.self) { destination in
                    switch destination {
                    case .signUp:
                        // TODO: SignUpView()
                        Text("회원가입 화면")
                    }
                }
        }
        .environment(coordinator)
    }
}
