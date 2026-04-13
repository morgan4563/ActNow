//
//  UploadProfileImageUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol UploadProfileImageUseCase {
    /// 이미지를 업로드한 뒤 프로필에 반영하고 갱신된 User를 반환
    func execute(imageData: Data) -> Single<User>
}

final class DefaultUploadProfileImageUseCase: UploadProfileImageUseCase {

    private let userRepository: UserRepository

    init(userRepository: UserRepository = DefaultUserRepository()) {
        self.userRepository = userRepository
    }

    func execute(imageData: Data) -> Single<User> {
        let fileName = "profile_\(Int(Date().timeIntervalSince1970)).jpg"

        return userRepository
            .uploadProfileImage(imageData: imageData, fileName: fileName)   // 1단계: 파일 업로드 → raw path
            .flatMap { [weak self] rawPath -> Single<User> in                // 2단계: 프로필에 반영
                guard let self else { return .error(NetworkError.invalidRequest) }
                return self.userRepository.updateProfile(
                    nick: nil,          // nil → JSON에서 키 자체 omit → 서버 기존값 유지
                    profileImage: rawPath,
                    phoneNum: nil,
                    introduction: nil
                )
            }
    }
}
