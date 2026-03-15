//
//  APIClient.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire
import RxSwift

// MARK: - 서버 공통 에러 응답 DTO

private struct ServerErrorDTO: Decodable {
    let message: String
}

/// Alamofire 기반 네트워크 클라이언트
/// - AuthInterceptor가 적용된 Session 사용
/// - 모든 요청을 RxSwift Single<T>로 반환
final class APIClient {

    static let shared = APIClient()

    private let session: Session

    private init() {
        session = Session(interceptor: AuthInterceptor.shared)
    }

    // MARK: - JSON 요청 → Single<T>

    func request<T: Decodable>(
        _ router: any RouterType,
        type: T.Type
    ) -> Single<T> {
        return Single<T>.create { [weak self] single in
            guard let self else {
                single(.failure(NetworkError.invalidRequest))
                return Disposables.create()
            }

            let dataRequest = self.session.request(router)
                .validate(statusCode: 200..<300)
                .responseData { response in
                    switch response.result {
                    case .success(let data):
                        do {
                            let value = try JSONDecoder().decode(T.self, from: data)
                            single(.success(value))
                        } catch {
                            single(.failure(NetworkError.decodingFailed))
                        }

                    case .failure(let afError):
                        // requestRetryFailed: 인터셉터가 doNotRetryWithError를 반환한 경우
                        // → 내부 retryError(ex. refreshTokenExpired)를 우선 전파
                        if case .requestRetryFailed(let retryError, _) = afError,
                           let networkError = retryError as? NetworkError {
                            single(.failure(networkError))
                            return
                        }
                        if let statusCode = response.response?.statusCode {
                            let serverMessage = response.data.flatMap {
                                try? JSONDecoder().decode(ServerErrorDTO.self, from: $0)
                            }?.message
                            single(.failure(NetworkError.from(statusCode: statusCode, message: serverMessage)))
                        } else {
                            single(.failure(NetworkError.invalidRequest))
                        }
                    }
                }

            return Disposables.create {
                dataRequest.cancel()
            }
        }
    }

    // MARK: - Multipart 업로드 → Single<T>

    func upload<T: Decodable>(
        _ router: any RouterType,
        multipartFormData: @escaping (MultipartFormData) -> Void,
        type: T.Type
    ) -> Single<T> {
        return Single<T>.create { [weak self] single in
            guard let self else {
                single(.failure(NetworkError.invalidRequest))
                return Disposables.create()
            }

            let dataRequest = self.session.upload(
                multipartFormData: multipartFormData,
                with: router
            )
            .validate(statusCode: 200..<300)
            .responseData { response in
                switch response.result {
                case .success(let data):
                    do {
                        let value = try JSONDecoder().decode(T.self, from: data)
                        single(.success(value))
                    } catch {
                        single(.failure(NetworkError.decodingFailed))
                    }

                case .failure(let afError):
                    if case .requestRetryFailed(let retryError, _) = afError,
                       let networkError = retryError as? NetworkError {
                        single(.failure(networkError))
                        return
                    }
                    if let statusCode = response.response?.statusCode {
                        let serverMessage = response.data.flatMap {
                            try? JSONDecoder().decode(ServerErrorDTO.self, from: $0)
                        }?.message
                        single(.failure(NetworkError.from(statusCode: statusCode, message: serverMessage)))
                    } else {
                        single(.failure(NetworkError.invalidRequest))
                    }
                }
            }

            return Disposables.create {
                dataRequest.cancel()
            }
        }
    }

    // MARK: - 응답 Body 없는 요청 (logout 등)

    func requestWithEmptyResponse(_ router: any RouterType) -> Single<Void> {
        return Single<Void>.create { [weak self] single in
            guard let self else {
                single(.failure(NetworkError.invalidRequest))
                return Disposables.create()
            }

            let dataRequest = self.session.request(router)
                .validate(statusCode: 200..<300)
                .responseData { response in
                    switch response.result {
                    case .success:
                        single(.success(()))

                    case .failure(let afError):
                        if case .requestRetryFailed(let retryError, _) = afError,
                           let networkError = retryError as? NetworkError {
                            single(.failure(networkError))
                            return
                        }
                        if let statusCode = response.response?.statusCode {
                            let serverMessage = response.data.flatMap {
                                try? JSONDecoder().decode(ServerErrorDTO.self, from: $0)
                            }?.message
                            single(.failure(NetworkError.from(statusCode: statusCode, message: serverMessage)))
                        } else {
                            single(.failure(NetworkError.invalidRequest))
                        }
                    }
                }

            return Disposables.create {
                dataRequest.cancel()
            }
        }
    }
}
