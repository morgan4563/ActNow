//
//  LoginViewModel.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Observation
import RxSwift
import RxCocoa

@Observable
final class LoginViewModel {

    // MARK: - UI State

    var email:             String  = ""
    var password:          String  = ""
    var isPasswordVisible: Bool    = false
    private(set) var isLoading: Bool = false
    var errorMessage: String? = nil

    var isLoginEnabled: Bool {
        !email.trimmingCharacters(in: .whitespaces).isEmpty && !password.isEmpty
    }

    // MARK: - Private

    private let loginTrigger  = PublishSubject<Void>()
    private let disposeBag    = DisposeBag()
    private let userRepository: UserRepository
    private let onLoginSuccess: () -> Void

    // MARK: - Init

    init(userRepository: UserRepository, onLoginSuccess: @escaping () -> Void) {
        self.userRepository = userRepository
        self.onLoginSuccess = onLoginSuccess
        bind()
    }

    // MARK: - Intent

    func login() {
        loginTrigger.onNext(())
    }

    // MARK: - Bind

    private func bind() {
        loginTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<Event<LoginResult>> in
                guard let self else { return .empty() }
                return self.userRepository
                    .login(email: self.email, password: self.password, deviceToken: nil)
                    .asObservable()
                    .materialize()
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                isLoading = false
                switch event {
                case .next:    onLoginSuccess()
                case .error(let error): errorMessage = error.localizedDescription
                default: break
                }
            })
            .disposed(by: disposeBag)
    }
}
