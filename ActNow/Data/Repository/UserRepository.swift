//
//  UserRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import Alamofire
import RxSwift

/// /v1/users 경로의 API
protocol UserRepository {
    func validateEmail(_ email: String) -> Single<String>
    func join(email: String, password: String, nick: String, phoneNum: String?, introduction: String?, deviceToken: String?) -> Single<LoginResult>
    func login(email: String, password: String, deviceToken: String?) -> Single<LoginResult>
    func kakaoLogin(oauthToken: String, deviceToken: String?) -> Single<LoginResult>
    func appleLogin(idToken: String, deviceToken: String?) -> Single<LoginResult>
    func logout() -> Single<Void>
    func updateDeviceToken(_ token: String) -> Single<Void>
    func fetchMyProfile() -> Single<User>
    func updateProfile(nick: String?, profileImage: String?, phoneNum: String?, introduction: String?) -> Single<User>
    func uploadProfileImage(imageData: Data, fileName: String) -> Single<String>
    func searchUsers(nick: String) -> Single<[UserSummary]>
}

final class DefaultUserRepository: UserRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/users/validation/email

    func validateEmail(_ email: String) -> Single<String> {
        apiClient.request(
            UserRouter.validateEmail(email: email),
            type: EmailValidationResponseDTO.self
        )
        .map { $0.message }
    }

    // MARK: - POST /v1/users/join

    func join(
        email: String,
        password: String,
        nick: String,
        phoneNum: String?,
        introduction: String?,
        deviceToken: String?
    ) -> Single<LoginResult> {
        let dto = JoinRequestDTO(
            email: email,
            password: password,
            nick: nick,
            phoneNum: phoneNum,
            introduction: introduction,
            deviceToken: deviceToken
        )
        return apiClient.request(UserRouter.join(body: dto), type: JoinResponseDTO.self)
            .do(onSuccess: { response in
                TokenStorage.shared.accessToken = response.accessToken
                TokenStorage.shared.refreshToken = response.refreshToken
            })
            .map { $0.toDomain() }
    }

    // MARK: - POST /v1/users/login

    func login(
        email: String,
        password: String,
        deviceToken: String?
    ) -> Single<LoginResult> {
        let dto = LoginRequestDTO(
            email: email,
            password: password,
            deviceToken: deviceToken
        )
        return apiClient.request(UserRouter.login(body: dto), type: LoginResponseDTO.self)
            .do(onSuccess: { response in
                TokenStorage.shared.accessToken = response.accessToken
                TokenStorage.shared.refreshToken = response.refreshToken
            })
            .map { $0.toDomain() }
    }

    // MARK: - POST /v1/users/login/kakao

    func kakaoLogin(
        oauthToken: String,
        deviceToken: String?
    ) -> Single<LoginResult> {
        let dto = KakaoLoginRequestDTO(
            oauthToken: oauthToken,
            deviceToken: deviceToken
        )
        return apiClient.request(UserRouter.kakaoLogin(body: dto), type: LoginResponseDTO.self)
            .do(onSuccess: { response in
                TokenStorage.shared.accessToken = response.accessToken
                TokenStorage.shared.refreshToken = response.refreshToken
            })
            .map { $0.toDomain() }
    }

    // MARK: - POST /v1/users/login/apple

    func appleLogin(
        idToken: String,
        deviceToken: String?
    ) -> Single<LoginResult> {
        let dto = AppleLoginRequestDTO(
            idToken: idToken,
            deviceToken: deviceToken
        )
        return apiClient.request(UserRouter.appleLogin(body: dto), type: LoginResponseDTO.self)
            .do(onSuccess: { response in
                TokenStorage.shared.accessToken = response.accessToken
                TokenStorage.shared.refreshToken = response.refreshToken
            })
            .map { $0.toDomain() }
    }

    // MARK: - POST /v1/users/logout

    func logout() -> Single<Void> {
        apiClient.requestWithEmptyResponse(UserRouter.logout)
            .do(onSuccess: { _ in
                TokenStorage.shared.clearAll()
            })
    }

    // MARK: - PUT /v1/users/deviceToken

    func updateDeviceToken(_ token: String) -> Single<Void> {
        let dto = DeviceTokenRequestDTO(deviceToken: token)
        return apiClient.requestWithEmptyResponse(UserRouter.updateDeviceToken(body: dto))
    }

    // MARK: - GET /v1/users/me/profile

    func fetchMyProfile() -> Single<User> {
        apiClient.request(UserRouter.myProfile, type: MyProfileResponseDTO.self)
            .map { $0.toDomain() }
    }

    // MARK: - PUT /v1/users/me/profile

    func updateProfile(
        nick: String?,
        profileImage: String?,
        phoneNum: String?,
        introduction: String?
    ) -> Single<User> {
        let dto = UpdateProfileRequestDTO(
            nick: nick,
            profileImage: profileImage,
            phoneNum: phoneNum,
            introduction: introduction
        )
        return apiClient.request(UserRouter.updateProfile(body: dto), type: MyProfileResponseDTO.self)
            .map { $0.toDomain() }
    }

    // MARK: - POST /v1/users/profile/image

    func uploadProfileImage(
        imageData: Data,
        fileName: String
    ) -> Single<String> {
        apiClient.upload(
            UserRouter.uploadProfileImage,
            multipartFormData: { formData in
                formData.append(
                    imageData,
                    withName: "profile",
                    fileName: fileName,
                    mimeType: "image/jpeg"
                )
            },
            type: ProfileImageResponseDTO.self
        )
        .map { $0.profileImage }
    }

    // MARK: - GET /v1/users/search

    func searchUsers(nick: String) -> Single<[UserSummary]> {
        apiClient.request(UserRouter.searchUsers(nick: nick), type: UserSearchResponseDTO.self)
            .map { dto in dto.data.map { $0.toDomain() } }
    }
}
