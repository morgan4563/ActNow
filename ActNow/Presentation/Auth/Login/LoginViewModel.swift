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
import KakaoSDKUser
import KakaoSDKAuth
import AuthenticationServices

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

    private let loginTrigger       = PublishSubject<Void>()
    private let kakaoLoginTrigger  = PublishSubject<String>()
    private let appleLoginTrigger  = PublishSubject<String>()
    private let disposeBag         = DisposeBag()
    private let userRepository: UserRepository
    private let onLoginSuccess: () -> Void

    // MARK: - Init

    init(userRepository: UserRepository = DefaultUserRepository(), onLoginSuccess: @escaping () -> Void) {
        self.userRepository = userRepository
        self.onLoginSuccess = onLoginSuccess
        bind()
    }

    // MARK: - Intent

    func login() {
        loginTrigger.onNext(())
    }

    func kakaoLogin() {
        if UserApi.isKakaoTalkLoginAvailable() {
            UserApi.shared.loginWithKakaoTalk { [weak self] oauthToken, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                guard let token = oauthToken?.accessToken else { return }
                self?.kakaoLoginTrigger.onNext(token)
            }
        } else {
            UserApi.shared.loginWithKakaoAccount { [weak self] oauthToken, error in
                if let error {
                    self?.errorMessage = error.localizedDescription
                    return
                }
                guard let token = oauthToken?.accessToken else { return }
                self?.kakaoLoginTrigger.onNext(token)
            }
        }
    }

    func appleLogin() {
        let provider = ASAuthorizationAppleIDProvider()
        let request = provider.createRequest()
        request.requestedScopes = [.fullName, .email]

        let controller = ASAuthorizationController(authorizationRequests: [request])
        let delegate = AppleLoginDelegate { [weak self] result in
            switch result {
            case .success(let idToken):
                self?.appleLoginTrigger.onNext(idToken)
            case .failure(let error):
                // 사용자가 취소한 경우 에러 표시 안 함
                if (error as? ASAuthorizationError)?.code == .canceled { return }
                self?.errorMessage = error.localizedDescription
            }
        }
        // delegate 강한 참조 유지
        _appleLoginDelegate = delegate
        controller.delegate = delegate
        controller.performRequests()
    }

    private var _appleLoginDelegate: AppleLoginDelegate?

    private var fcmToken: String? {
        UserDefaults.standard.string(forKey: "fcmToken")
    }

    // MARK: - Bind

    private func bind() {
        loginTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<Event<LoginResult>> in
                guard let self else { return .empty() }
                return self.userRepository
                    .login(email: self.email, password: self.password, deviceToken: self.fcmToken)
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

        // 카카오 로그인: oauthToken → 서버 로그인
        kakaoLoginTrigger
            .do(onNext: { [weak self] _ in self?.isLoading = true })
            .flatMapLatest { [weak self] oauthToken -> Observable<Event<LoginResult>> in
                guard let self else { return .empty() }
                return self.userRepository
                    .kakaoLogin(oauthToken: oauthToken, deviceToken: self.fcmToken)
                    .asObservable()
                    .materialize()
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                self.isLoading = false
                switch event {
                case .next:         self.onLoginSuccess()
                case .error(let e): self.errorMessage = e.localizedDescription
                default: break
                }
            })
            .disposed(by: disposeBag)

        // Apple 로그인: idToken → 서버 로그인
        appleLoginTrigger
            .do(onNext: { [weak self] _ in self?.isLoading = true })
            .flatMapLatest { [weak self] idToken -> Observable<Event<LoginResult>> in
                guard let self else { return .empty() }
                return self.userRepository
                    .appleLogin(idToken: idToken, deviceToken: self.fcmToken)
                    .asObservable()
                    .materialize()
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] event in
                guard let self else { return }
                self.isLoading = false
                self._appleLoginDelegate = nil  // delegate 해제
                switch event {
                case .next:         self.onLoginSuccess()
                case .error(let e): self.errorMessage = e.localizedDescription
                default: break
                }
            })
            .disposed(by: disposeBag)
    }
}

// MARK: - Apple Login Delegate

private final class AppleLoginDelegate: NSObject, ASAuthorizationControllerDelegate {

    private let completion: (Result<String, Error>) -> Void

    init(completion: @escaping (Result<String, Error>) -> Void) {
        self.completion = completion
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let identityToken = credential.identityToken,
              let idToken = String(data: identityToken, encoding: .utf8)
        else {
            completion(.failure(NSError(
                domain: "AppleLogin",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "Apple ID 토큰을 가져올 수 없습니다."]
            )))
            return
        }
        completion(.success(idToken))
    }

    func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        completion(.failure(error))
    }
}
