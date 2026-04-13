//
//  SignUpViewModel.swift
//  ActNow
//
//  Created by hyunMac on 3/25/26.
//

import Foundation
import Observation
import RxSwift

@Observable
final class SignUpViewModel {

    // MARK: - UI State

    var email: String = ""
    var password: String = ""
    var passwordConfirm: String = ""
    var nick: String = ""
    var phoneNum: String = ""
    var isPasswordVisible: Bool = false

    private(set) var isLoading: Bool = false
    private(set) var emailValidationMessage: String? = nil
    private(set) var isEmailValid: Bool = false
    var errorMessage: String? = nil
    var signUpSuccessMessage: String? = nil

    // MARK: - Validation

    var isPasswordMatch: Bool {
        !password.isEmpty && password == passwordConfirm
    }

    var passwordMismatchMessage: String? {
        guard !passwordConfirm.isEmpty else { return nil }
        return isPasswordMatch ? nil : "비밀번호가 일치하지 않습니다"
    }

    var isSignUpEnabled: Bool {
        isEmailValid
        && !password.isEmpty
        && isPasswordMatch
        && !nick.trimmingCharacters(in: .whitespaces).isEmpty
    }

    // MARK: - Private

    private let validateEmailTrigger = PublishSubject<Void>()
    private let signUpTrigger = PublishSubject<Void>()
    private let disposeBag = DisposeBag()
    private let userRepository: UserRepository
    private let onSignUpSuccess: () -> Void

    // MARK: - Init

    init(userRepository: UserRepository = DefaultUserRepository(),
         onSignUpSuccess: @escaping () -> Void) {
        self.userRepository = userRepository
        self.onSignUpSuccess = onSignUpSuccess
        bind()
    }

    // MARK: - Intent

    func validateEmail() {
        validateEmailTrigger.onNext(())
    }

    func signUp() {
        signUpTrigger.onNext(())
    }

    func resetEmailValidation() {
        isEmailValid = false
        emailValidationMessage = nil
    }

    func reset() {
        email = ""
        password = ""
        passwordConfirm = ""
        nick = ""
        phoneNum = ""
        isPasswordVisible = false
        isEmailValid = false
        emailValidationMessage = nil
        errorMessage = nil
        signUpSuccessMessage = nil
    }

    // MARK: - Bind

    private func bind() {
        // 이메일 중복 확인
        validateEmailTrigger
            .flatMapLatest { [weak self] _ -> Observable<Event<String>> in
                guard let self else { return .empty() }
                let email = self.email.trimmingCharacters(in: .whitespaces)
                guard !email.isEmpty else { return .empty() }
                return self.userRepository
                    .validateEmail(email)
                    .asObservable()
                    .materialize()
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                switch event {
                case .next(let message):
                    self.isEmailValid = true
                    self.emailValidationMessage = message
                case .error(let error):
                    self.isEmailValid = false
                    self.emailValidationMessage = error.localizedDescription
                default:
                    break
                }
            })
            .disposed(by: disposeBag)

        // 회원가입
        signUpTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<Event<LoginResult>> in
                guard let self else { return .empty() }
                let phone = self.phoneNum.trimmingCharacters(in: .whitespaces)
                return self.userRepository
                    .join(
                        email: self.email,
                        password: self.password,
                        nick: self.nick,
                        phoneNum: phone.isEmpty ? nil : phone,
                        introduction: nil,
                        deviceToken: nil
                    )
                    .asObservable()
                    .materialize()
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                self.isLoading = false
                switch event {
                case .next:
                    self.signUpSuccessMessage = "회원가입이 완료되었습니다!"
                case .error(let error):
                    self.errorMessage = error.localizedDescription
                default:
                    break
                }
            })
            .disposed(by: disposeBag)
    }
}
