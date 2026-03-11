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

    // MARK: - Input

    struct Input {
        /// 이메일 입력값 (현재 값 보유)
        let email: BehaviorRelay<String>
        /// 비밀번호 입력값 (현재 값 보유)
        let password: BehaviorRelay<String>
        /// 로그인 버튼 탭 이벤트
        let loginTap: PublishRelay<Void>
    }

    // MARK: - Output

    struct Output {
        let isLoginEnabled: Driver<Bool>
        let isLoading: Driver<Bool>
        let errorMessage: Driver<String?>
        let loginSuccess: Driver<Void>
    }

    // MARK: - Properties

    let input = Input(
        email: BehaviorRelay(value: ""),
        password: BehaviorRelay(value: ""),
        loginTap: PublishRelay()
    )

    /// 비밀번호 표시 여부 — 순수 UI 상태
    var isPasswordVisible = false

    // Output → @Observable 프로퍼티 (SwiftUI 자동 추적)
    private(set) var isLoginEnabled = false
    private(set) var isLoading = false
    var errorMessage: String? = nil

    private let disposeBag = DisposeBag()
    private let userRepository: UserRepository
    private let onLoginSuccess: () -> Void

    // MARK: - Init

    init(userRepository: UserRepository, onLoginSuccess: @escaping () -> Void) {
        self.userRepository = userRepository
        self.onLoginSuccess = onLoginSuccess

        let output = transform(input: input)
        bind(output: output)
    }

    // MARK: - Transform

    private func transform(input: Input) -> Output {
        let isLoadingRelay = BehaviorRelay<Bool>(value: false)

        let isLoginEnabled = Observable
            .combineLatest(input.email, input.password) { email, password in
                !email.trimmingCharacters(in: .whitespaces).isEmpty && !password.isEmpty
            }
            .asDriver(onErrorJustReturn: false)

        let loginResult = input.loginTap
            .do(onNext: { isLoadingRelay.accept(true) })
            .withLatestFrom(Observable.combineLatest(input.email, input.password))
            .flatMapLatest { [weak self] email, password -> Observable<Event<LoginResult>> in
                guard let self else { return .empty() }
                return self.userRepository
                    .login(email: email, password: password, deviceToken: nil)
                    .asObservable()
                    .materialize()
            }
            .do(onNext: { _ in isLoadingRelay.accept(false) })
            .share()

        let loginSuccess = loginResult
            .compactMap { event -> Void? in
                guard case .next = event else { return nil }
                return ()
            }
            .asDriver(onErrorJustReturn: ())

        let errorMessage = loginResult
            .compactMap { event -> String? in
                guard case .error(let error) = event else { return nil }
                return error.localizedDescription
            }
            .asDriver(onErrorJustReturn: nil)

        return Output(
            isLoginEnabled: isLoginEnabled,
            isLoading: isLoadingRelay.asDriver(onErrorJustReturn: false),
            errorMessage: errorMessage,
            loginSuccess: loginSuccess
        )
    }

    // MARK: - Bind Output → @Observable 프로퍼티

    private func bind(output: Output) {
        output.isLoginEnabled
            .drive(onNext: { [weak self] in self?.isLoginEnabled = $0 })
            .disposed(by: disposeBag)

        output.isLoading
            .drive(onNext: { [weak self] in self?.isLoading = $0 })
            .disposed(by: disposeBag)

        output.errorMessage
            .drive(onNext: { [weak self] in self?.errorMessage = $0 })
            .disposed(by: disposeBag)

        output.loginSuccess
            .drive(onNext: { [weak self] in self?.onLoginSuccess() })
            .disposed(by: disposeBag)
    }
}
