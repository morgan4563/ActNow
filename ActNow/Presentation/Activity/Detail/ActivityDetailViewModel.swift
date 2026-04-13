//
//  ActivityDetailViewModel.swift
//  ActNow
//
//  Created by hyunMac on 3/13/26.
//

import Foundation
import Observation
import CoreLocation
import RxSwift
import RxCocoa

@Observable
final class ActivityDetailViewModel {

    // MARK: - UI State

    private(set) var activity:         ActivityDetail? = nil
    private(set) var isLoading:        Bool            = false
    private(set) var errorMessage:     String?         = nil
    private(set) var selectedDate:     String?         = nil
    private(set) var selectedTime:     String?         = nil
    private(set) var resolvedAddress:  String?         = nil

    /// keep 상태: 낙관적 UI로 즉시 변경, 초기엔 activity 값 사용
    private var isKeepOverride: Bool? = nil
    private var keepCountOverride: Int? = nil
    var isKeep: Bool { isKeepOverride ?? activity?.isKeep ?? false }
    var keepCount: Int { keepCountOverride ?? activity?.keepCount ?? 0 }

    /// 별점 요약
    private(set) var averageRating: Double = 0
    private(set) var totalReviewCount: Int = 0

    /// 채팅방 생성 결과 (View에서 navigation에 사용)
    var chatDestination: (roomId: String, opponentId: String, opponentNick: String, opponentProfileImage: String?)? = nil

    // MARK: - Private

    private let fetchTrigger = PublishSubject<Void>()
    private let keepTrigger  = PublishSubject<Void>()

    private let activityId:              String
    private let fetchDetailUseCase:      FetchActivityDetailUseCase
    private let toggleActivityKeepUseCase: ToggleActivityKeepUseCase
    private let createChatRoomUseCase:   CreateChatRoomUseCase
    private let fetchReviewRatingsUseCase: FetchReviewRatingsUseCase
    private let disposeBag = DisposeBag()

    // MARK: - Init

    init(
        activityId:                String,
        fetchDetailUseCase:        FetchActivityDetailUseCase,
        toggleActivityKeepUseCase: ToggleActivityKeepUseCase,
        createChatRoomUseCase:     CreateChatRoomUseCase,
        fetchReviewRatingsUseCase: FetchReviewRatingsUseCase
    ) {
        self.activityId              = activityId
        self.fetchDetailUseCase      = fetchDetailUseCase
        self.toggleActivityKeepUseCase = toggleActivityKeepUseCase
        self.createChatRoomUseCase   = createChatRoomUseCase
        self.fetchReviewRatingsUseCase = fetchReviewRatingsUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() {
        fetchTrigger.onNext(())
    }

    func toggleKeep() {
        // 낙관적 UI: 즉시 토글
        let newKeep = !isKeep
        isKeepOverride = newKeep
        keepCountOverride = keepCount + (newKeep ? 1 : -1)
        keepTrigger.onNext(())
    }

    func selectDate(_ date: String) {
        selectedDate = date
        selectedTime = nil
    }

    func selectTime(_ time: String) {
        selectedTime = time
    }

    /// 채팅방 생성(조회) — 액티비티 생성자와 1:1 채팅
    func openChat() {
        guard let creator = activity?.creator else { return }
        createChatRoomUseCase.execute(opponentId: creator.id)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] room in
                    guard let self else { return }
                    // participants에서 상대방 찾기, 못 찾으면 creator 정보 사용
                    let myId = TokenStorage.shared.userId
                    let opponent = room.participants.first(where: { $0.id != myId })
                        ?? UserSummary(
                            id: creator.id,
                            nick: creator.nick,
                            profileImage: creator.profileImage,
                            introduction: creator.introduction
                        )
                    self.chatDestination = (
                        roomId: room.id,
                        opponentId: opponent.id,
                        opponentNick: opponent.nick,
                        opponentProfileImage: opponent.profileImage
                    )
                },
                onFailure: { [weak self] error in
                    self?.errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    // MARK: - Helpers

    /// 리뷰 목록 이동용
    var activityIdForReview: String { activityId }

    /// 날짜 + 시간 모두 선택 시 결제 진행 가능
    var canReserve: Bool { selectedDate != nil && selectedTime != nil }

    var selectedReservationItem: ActivityReservationItem? {
        activity?.reservationList.first { $0.itemName == selectedDate }
    }

    // MARK: - Private Helpers

    private func fetchRatings() {
        fetchReviewRatingsUseCase.execute(activityId: activityId)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] ratings in
                    guard let self else { return }
                    let total = ratings.reduce(0) { $0 + $1.count }
                    let sum = ratings.reduce(0) { $0 + $1.rating * $1.count }
                    self.totalReviewCount = total
                    self.averageRating = total > 0 ? Double(sum) / Double(total) : 0
                },
                onFailure: { _ in }
            )
            .disposed(by: disposeBag)
    }

    private func reverseGeocode(latitude: Double, longitude: Double) {
        let location = CLLocation(latitude: latitude, longitude: longitude)
        CLGeocoder().reverseGeocodeLocation(location) { [weak self] placemarks, _ in
            guard let placemark = placemarks?.first else { return }
            let address = [placemark.name, placemark.locality, placemark.country]
                .compactMap { $0 }
                .joined(separator: ", ")
            DispatchQueue.main.async {
                self?.resolvedAddress = address
            }
        }
    }

    // MARK: - Bind

    private func bind() {

        // ── 1. 상세 fetch ─────────────────────────────────────────────────
        fetchTrigger
            .do(onNext: { [weak self] in self?.isLoading = true })
            .flatMapLatest { [weak self] _ -> Observable<ActivityDetail> in
                guard let self else { return .empty() }
                return self.fetchDetailUseCase
                    .execute(activityId: self.activityId)
                    .asObservable()
                    .catch { [weak self] error in
                        self?.errorMessage = error.localizedDescription
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] detail in
                guard let self else { return }
                activity     = detail
                isLoading    = false
                selectedDate = detail.reservationList.first?.itemName
                reverseGeocode(
                    latitude:  detail.geolocation.latitude,
                    longitude: detail.geolocation.longitude
                )
                fetchRatings()
            })
            .disposed(by: disposeBag)

        // ── 2. Keep 토글 ──────────────────────────────────────────────────
        keepTrigger
            .flatMapLatest { [weak self] _ -> Observable<Bool> in
                guard let self else { return .empty() }
                return self.toggleActivityKeepUseCase
                    .execute(activityId: self.activityId, keepStatus: self.isKeep)
                    .asObservable()
                    .catch { [weak self] error in
                        // API 실패 시 되돌리기
                        print("❤️ [Keep 토글 실패] \(error)")
                        guard let self else { return .empty() }
                        DispatchQueue.main.async {
                            let reverted = !self.isKeep
                            self.isKeepOverride = reverted
                            self.keepCountOverride = self.keepCount + (reverted ? 1 : -1)
                        }
                        return .empty()
                    }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] status in
                guard let self else { return }
                self.isKeepOverride = status
                // 알림 발송 → 목록 화면 동기화
                NotificationCenter.default.post(
                    name: .activityKeepDidChange,
                    object: self,
                    userInfo: [
                        "activityId": self.activityId,
                        "isKeep": status,
                        "keepCount": self.keepCount
                    ]
                )
            })
            .disposed(by: disposeBag)
    }
}
