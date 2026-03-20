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

    /// keep 상태: 서버 응답 후 덮어쓰기, 초기엔 activity.isKeep 사용
    private var isKeepOverride: Bool? = nil
    var isKeep: Bool { isKeepOverride ?? activity?.isKeep ?? false }

    // MARK: - Private

    private let fetchTrigger = PublishSubject<Void>()
    private let keepTrigger  = PublishSubject<Void>()

    private let activityId: String
    private let fetchDetailUseCase: FetchActivityDetailUseCase
    private let activityRepository: ActivityRepository
    private let disposeBag = DisposeBag()

    // MARK: - Init

    init(
        activityId: String,
        fetchDetailUseCase: FetchActivityDetailUseCase = DefaultFetchActivityDetailUseCase(),
        activityRepository: ActivityRepository = DefaultActivityRepository()
    ) {
        self.activityId = activityId
        self.fetchDetailUseCase = fetchDetailUseCase
        self.activityRepository = activityRepository
        bind()
    }

    // MARK: - Intent

    func onAppear() {
        fetchTrigger.onNext(())
    }

    func toggleKeep() {
        keepTrigger.onNext(())
    }

    func selectDate(_ date: String) {
        selectedDate = date
        selectedTime = nil
    }

    func selectTime(_ time: String) {
        selectedTime = time
    }

    // MARK: - Helpers

    /// 날짜 + 시간 모두 선택 시 결제 진행 가능
    var canReserve: Bool { selectedDate != nil && selectedTime != nil }

    var selectedReservationItem: ActivityReservationItem? {
        activity?.reservationList.first { $0.itemName == selectedDate }
    }

    // MARK: - Private Helpers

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
            })
            .disposed(by: disposeBag)

        // ── 2. Keep 토글 ──────────────────────────────────────────────────
        keepTrigger
            .flatMapLatest { [weak self] _ -> Observable<Bool> in
                guard let self else { return .empty() }
                return self.activityRepository
                    .toggleKeep(activityId: self.activityId)
                    .asObservable()
                    .catch { _ in .empty() }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] status in
                self?.isKeepOverride = status
            })
            .disposed(by: disposeBag)
    }
}
