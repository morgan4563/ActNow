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
        Single<T>.create { [weak self] single in
            guard let self else {
                single(.failure(NetworkError.invalidRequest))
                return Disposables.create()
            }
            let req = self.session.request(router)
                .validate(statusCode: 200..<300)
                .responseData { response in
                    switch response.result {
                    case .success(let data):
                        do {
                            single(.success(try JSONDecoder().decode(T.self, from: data)))
                        } catch {
                            single(.failure(NetworkError.decodingFailed))
                        }
                    case .failure(let afError):
                        single(.failure(self.mapError(afError, response: response)))
                    }
                }
            return Disposables.create { req.cancel() }
        }
    }

    // MARK: - Multipart 업로드 → Single<T>

    func upload<T: Decodable>(
        _ router: any RouterType,
        multipartFormData: @escaping (MultipartFormData) -> Void,
        type: T.Type
    ) -> Single<T> {
        Single<T>.create { [weak self] single in
            guard let self else {
                single(.failure(NetworkError.invalidRequest))
                return Disposables.create()
            }
            let req = self.session
                .upload(multipartFormData: multipartFormData, with: router)
                .validate(statusCode: 200..<300)
                .responseData { response in
                    switch response.result {
                    case .success(let data):
                        do {
                            single(.success(try JSONDecoder().decode(T.self, from: data)))
                        } catch {
                            single(.failure(NetworkError.decodingFailed))
                        }
                    case .failure(let afError):
                        single(.failure(self.mapError(afError, response: response)))
                    }
                }
            return Disposables.create { req.cancel() }
        }
    }

    // MARK: - 응답 Body 없는 요청 (logout 등)

    func requestWithEmptyResponse(_ router: any RouterType) -> Single<Void> {
        Single<Void>.create { [weak self] single in
            guard let self else {
                single(.failure(NetworkError.invalidRequest))
                return Disposables.create()
            }
            let req = self.session.request(router)
                .validate(statusCode: 200..<300)
                .responseData { response in
                    // HTTP 상태코드가 2xx면 Alamofire 내부 결과와 무관하게 성공 처리
                    // (retry 메커니즘과의 충돌로 200이 .failure로 오는 케이스 방어)
                    if let statusCode = response.response?.statusCode,
                       (200..<300).contains(statusCode) {
                        single(.success(()))
                        return
                    }
                    switch response.result {
                    case .success:
                        single(.success(()))
                    case .failure(let afError):
                        single(.failure(self.mapError(afError, response: response)))
                    }
                }
            return Disposables.create { req.cancel() }
        }
    }

    // MARK: - Private

    /// AFError → NetworkError 변환 (3개 메서드 공통)
    /// - requestRetryFailed: 인터셉터가 doNotRetryWithError를 반환한 경우 내부 에러 우선 전파
    private func mapError(_ afError: AFError, response: AFDataResponse<Data>) -> NetworkError {
        if case .requestRetryFailed(let retryError, _) = afError,
           let networkError = retryError as? NetworkError {
            return networkError
        }
        if let statusCode = response.response?.statusCode {
            let message = response.data.flatMap {
                try? JSONDecoder().decode(ServerErrorDTO.self, from: $0)
            }?.message
            return NetworkError.from(statusCode: statusCode, message: message)
        }
        return NetworkError.invalidRequest
    }
}
