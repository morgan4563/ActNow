//
//  ChatListViewModel.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import Foundation
import Observation
import RxSwift

@Observable
final class ChatListViewModel {

    // MARK: - UI State

    private(set) var chatRooms: [ChatRoom] = []
    private(set) var isLoading: Bool = false
    var errorMessage: String? = nil

    // MARK: - Private

    private let fetchTrigger = PublishSubject<Void>()
    private let disposeBag = DisposeBag()
    private let fetchChatRoomListUseCase: FetchChatRoomListUseCase

    // MARK: - Init

    init(fetchChatRoomListUseCase: FetchChatRoomListUseCase) {
        self.fetchChatRoomListUseCase = fetchChatRoomListUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() {
        fetchTrigger.onNext(())
    }

    func refresh() {
        fetchTrigger.onNext(())
    }

    /// 상대방 정보 추출 (participants에서 내가 아닌 사람)
    func opponent(in room: ChatRoom) -> UserSummary? {
        let myId = TokenStorage.shared.userId
        return room.participants.first { $0.id != myId }
    }

    // MARK: - Bind

    private func bind() {
        fetchTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<[ChatRoom]> in
                guard let self else { return .empty() }
                return self.fetchChatRoomListUseCase.execute()
                    .asObservable()
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        return .just([])
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] rooms in
                self?.chatRooms = rooms
                self?.isLoading = false
            })
            .disposed(by: disposeBag)
    }
}
