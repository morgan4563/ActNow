//
//  SendPushUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol SendPushUseCase {
    func execute(userId: String, title: String, subtitle: String?, body: String, chatRoomId: String?) -> Single<Void>
}

final class DefaultSendPushUseCase: SendPushUseCase {

    private let pushRepository: PushRepository

    init(pushRepository: PushRepository = DefaultPushRepository()) {
        self.pushRepository = pushRepository
    }

    func execute(userId: String, title: String, subtitle: String?, body: String, chatRoomId: String?) -> Single<Void> {
        pushRepository.sendPush(userId: userId, title: title, subtitle: subtitle, body: body, chatRoomId: chatRoomId)
    }
}
