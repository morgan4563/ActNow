//
//  AuthInterceptor.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire

/// Alamofire RequestInterceptor 구현체
/// - adapt: 모든 요청에 최신 Access Token 자동 첨부
/// - retry: 419(토큰 만료) 시 갱신 후 원래 요청 재시도
/// - NSLock으로 동시 갱신 요청 방지 (큐에 대기시킨 뒤 한 번만 갱신)
final class AuthInterceptor: RequestInterceptor {

    static let shared = AuthInterceptor()
    private init() {}

    private let lock = NSLock()
    private var isRefreshing = false
    private var pendingRequests: [(RetryResult) -> Void] = []

    /// 인터셉터 없는 별도 Session (토큰 갱신 전용, 재귀 방지)
    private lazy var refreshSession: Session = {
        Session(configuration: .default)
    }()

    // MARK: - Adapt (요청 전 토큰 첨부)

    func adapt(
        _ urlRequest: URLRequest,
        for session: Session,
        completion: @escaping (Result<URLRequest, Error>) -> Void
    ) {
        var request = urlRequest

        // 최신 Access Token으로 덮어쓰기
        if let accessToken = TokenStorage.shared.accessToken {
            request.setValue(
                accessToken,
                forHTTPHeaderField: APIConstants.Header.authorization
            )
        }

        completion(.success(request))
    }

    // MARK: - Retry (419/418 처리)

    func retry(
        _ request: Request,
        for session: Session,
        dueTo error: Error,
        completion: @escaping (RetryResult) -> Void
    ) {
        // request.task?.response 가 nil 인 경우도 대비해 AFError 에서 직접 추출
        let statusCode: Int
        if let code = (request.task?.response as? HTTPURLResponse)?.statusCode {
            statusCode = code
        } else if let afError = error.asAFError,
                  case .responseValidationFailed(let reason) = afError,
                  case .unacceptableStatusCode(let code) = reason {
            statusCode = code
        } else {
            print("⚠️ [AuthInterceptor] retry — status code 추출 실패, doNotRetry")
            completion(.doNotRetry)
            return
        }

        print("🔵 [AuthInterceptor] retry 진입 — statusCode: \(statusCode)")

        switch statusCode {
        case APIConstants.StatusCode.expiredAccessToken:
            // clearAll() 이후 재진입 방지 — 이미 토큰이 삭제된 상태면 즉시 중단
            guard TokenStorage.shared.refreshToken != nil else {
                print("⚠️ [AuthInterceptor] 리프레시 토큰 없음 — 재시도 중단 (이미 로그아웃 처리됨)")
                completion(.doNotRetry)
                return
            }
            // 419: Access Token 만료 → 갱신 시도
            lock.lock()
            pendingRequests.append(completion)

            if !isRefreshing {
                isRefreshing = true
                lock.unlock()

                performTokenRefresh { [weak self] succeeded in
                    guard let self else { return }
                    self.lock.lock()
                    defer {
                        self.pendingRequests.removeAll()
                        self.isRefreshing = false
                        self.lock.unlock()
                    }

                    self.pendingRequests.forEach { pendingCompletion in
                        if succeeded {
                            pendingCompletion(.retry)
                        } else {
                            pendingCompletion(.doNotRetryWithError(
                                NetworkError.refreshTokenExpired
                            ))
                        }
                    }
                }
            } else {
                lock.unlock()
            }

        case APIConstants.StatusCode.expiredRefreshToken:
            // 418: Refresh Token 만료 → 로그아웃
            print("🔴 [AuthInterceptor] 리프레시 토큰 만료(418) — 토큰 삭제 후 로그인 화면으로 이동")
            TokenStorage.shared.clearAll()
            NotificationCenter.default.post(
                name: .refreshTokenExpired,
                object: nil
            )
            completion(.doNotRetryWithError(NetworkError.refreshTokenExpired))

        default:
            completion(.doNotRetry)
        }
    }

    // MARK: - 토큰 갱신 요청 (별도 Session 사용)

    private func performTokenRefresh(completion: @escaping (Bool) -> Void) {
        guard let url = URL(string: BaseURL.activityURL + "/v1/auth/refresh") else {
            completion(false)
            return
        }

        var request = URLRequest(url: url)
        request.method = .get
        request.setValue(
            SecretKey.SecretAPIKey,
            forHTTPHeaderField: APIConstants.Header.sesacKey
        )
        request.setValue(
            TokenStorage.shared.accessToken,
            forHTTPHeaderField: APIConstants.Header.authorization
        )
        request.setValue(
            TokenStorage.shared.refreshToken,
            forHTTPHeaderField: APIConstants.Header.refreshToken
        )

        print("🟡 [AuthInterceptor] performTokenRefresh 시작")

        refreshSession.request(request)
            .validate(statusCode: 200..<300)
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let dto = try JSONDecoder().decode(
                            TokenRefreshResponseDTO.self,
                            from: data
                        )
                        TokenStorage.shared.accessToken = dto.accessToken
                        TokenStorage.shared.refreshToken = dto.refreshToken
                        print("🟢 [AuthInterceptor] 토큰 갱신 성공")
                        completion(true)
                    } catch {
                        print("🔴 [AuthInterceptor] 토큰 디코딩 실패: \(error)")
                        completion(false)
                    }

                case .failure(let afError):
                    let code = response.response?.statusCode ?? -1
                    print("🔴 [AuthInterceptor] 토큰 갱신 실패 — statusCode: \(code), error: \(afError)")
                    // 418: Refresh Token 만료, 401: 유효하지 않은 토큰 → 재로그인
                    let needsRelogin = (code == APIConstants.StatusCode.expiredRefreshToken ||
                                        code == APIConstants.StatusCode.unauthorized)
                    if needsRelogin {
                        print("🔴 [AuthInterceptor] 리프레시 토큰 만료(statusCode: \(code)) — 토큰 삭제 후 로그인 화면으로 이동")
                        TokenStorage.shared.clearAll()
                        DispatchQueue.main.async {
                            NotificationCenter.default.post(
                                name: .refreshTokenExpired,
                                object: nil
                            )
                        }
                    }
                    completion(false)
                }
            }
    }
}

// MARK: - Notification Name

extension Notification.Name {
    static let refreshTokenExpired = Notification.Name("refreshTokenExpired")
}
