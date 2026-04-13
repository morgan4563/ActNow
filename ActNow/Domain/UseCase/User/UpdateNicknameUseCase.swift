//
//  UpdateNicknameUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol UpdateNicknameUseCase {
    func execute(nick: String) -> Single<User>
}

final class DefaultUpdateNicknameUseCase: UpdateNicknameUseCase {

    private let userRepository: UserRepository

    init(userRepository: UserRepository = DefaultUserRepository()) {
        self.userRepository = userRepository
    }

    func execute(nick: String) -> Single<User> {
        userRepository.updateProfile(
            nick: nick,
            profileImage: nil,   // nil → JSON에서 omit → 서버 기존값 유지
            phoneNum: nil,
            introduction: nil
        )
    }
}
