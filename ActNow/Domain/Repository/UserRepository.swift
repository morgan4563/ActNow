//
//  UserRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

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
