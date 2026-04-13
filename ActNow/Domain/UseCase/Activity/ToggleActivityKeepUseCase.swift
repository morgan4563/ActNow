//
//  ToggleActivityKeepUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol ToggleActivityKeepUseCase {
    /// keepStatus: true = 킵 추가, false = 킵 취소. 변경 후 서버 상태(isKept)를 반환
    func execute(activityId: String, keepStatus: Bool) -> Single<Bool>
}

final class DefaultToggleActivityKeepUseCase: ToggleActivityKeepUseCase {

    private let activityRepository: ActivityRepository

    init(activityRepository: ActivityRepository = DefaultActivityRepository()) {
        self.activityRepository = activityRepository
    }

    func execute(activityId: String, keepStatus: Bool) -> Single<Bool> {
        activityRepository.toggleKeep(activityId: activityId, keepStatus: keepStatus)
    }
}
