//
//  FetchMyProfileUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchMyProfileUseCase {
    func execute() -> Single<User>
}

final class DefaultFetchMyProfileUseCase: FetchMyProfileUseCase {

    private let userRepository: UserRepository

    init(userRepository: UserRepository = DefaultUserRepository()) {
        self.userRepository = userRepository
    }

    func execute() -> Single<User> {
        userRepository.fetchMyProfile()
    }
}
