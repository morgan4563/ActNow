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
    let signUpViewModel: SignUpViewModel

    init(onLoginSuccess: @escaping () -> Void) {
        loginViewModel = LoginViewModel(
            userRepository: DefaultUserRepository(),
            onLoginSuccess: onLoginSuccess
        )
        signUpViewModel = SignUpViewModel(
            onSignUpSuccess: {}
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

    init(onLoginSuccess: @escaping () -> Void) {
        _coordinator = State(initialValue: AuthCoordinator(onLoginSuccess: onLoginSuccess))
    }

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            LoginView(viewModel: coordinator.loginViewModel)
                .navigationDestination(for: AuthDestination.self) { destination in
                    switch destination {
                    case .signUp:
                        SignUpView(viewModel: coordinator.signUpViewModel)
                    }
                }
        }
        .environment(coordinator)
    }
}
