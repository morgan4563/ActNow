//
//  ProfileViewModel.swift
//  ActNow
//

import Foundation
import RxSwift

@Observable
final class ProfileViewModel {

    // MARK: - UI State

    private(set) var user: User?
    private(set) var orders: [Order]            = []
    private(set) var reviewRatings: [String: Int] = [:]   // reviewId → rating
    private(set) var isLoading                  = false
    private(set) var isImageUploading           = false
    private(set) var isNickSaving               = false
    private(set) var isEditingNick              = false
    var nickInput                               = ""
    var searchText                              = ""
    var errorMessage: String?

    // MARK: - Computed

    /// 검색 필터 적용된 주문 목록
    var filteredOrders: [Order] {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return orders }
        return orders.filter {
            ($0.activity.title   ?? "").localizedCaseInsensitiveContains(searchText) ||
            ($0.activity.country ?? "").localizedCaseInsensitiveContains(searchText) ||
            ($0.activity.category ?? "").localizedCaseInsensitiveContains(searchText)
        }
    }

    /// 총 사용 금액
    var totalSpent: Int {
        orders.reduce(0) { $0 + $1.totalPrice }
    }

    /// 누적 적립 포인트
    var totalPoints: Int {
        orders.compactMap { $0.activity.pointReward }
              .reduce(0) { $0 + Int($1) }
    }

    /// 카테고리별 주문 수 랭킹 (최대 3개)
    var categoryRanks: [(rank: Int, category: String)] {
        let counts = Dictionary(grouping: orders, by: { $0.activity.category ?? "기타" })
            .mapValues { $0.count }
            .sorted { $0.value > $1.value }
        return zip(1..., counts.prefix(3)).map { (rank: $0.0, category: $0.1.key) }
    }

    // MARK: - Private

    private let fetchTrigger    = PublishSubject<Void>()
    private let disposeBag      = DisposeBag()

    private let fetchMyProfileUseCase:     FetchMyProfileUseCase
    private let fetchOrderListUseCase:     FetchOrderListUseCase
    private let fetchReviewDetailUseCase:  FetchReviewDetailUseCase
    private let uploadProfileImageUseCase: UploadProfileImageUseCase
    private let updateNicknameUseCase:     UpdateNicknameUseCase

    // MARK: - Init

    init(
        fetchMyProfileUseCase:     FetchMyProfileUseCase,
        fetchOrderListUseCase:     FetchOrderListUseCase,
        fetchReviewDetailUseCase:  FetchReviewDetailUseCase,
        uploadProfileImageUseCase: UploadProfileImageUseCase,
        updateNicknameUseCase:     UpdateNicknameUseCase
    ) {
        self.fetchMyProfileUseCase     = fetchMyProfileUseCase
        self.fetchOrderListUseCase     = fetchOrderListUseCase
        self.fetchReviewDetailUseCase  = fetchReviewDetailUseCase
        self.uploadProfileImageUseCase = uploadProfileImageUseCase
        self.updateNicknameUseCase     = updateNicknameUseCase
        bind()
    }

    // MARK: - Intent

    func onAppear() { fetchTrigger.onNext(()) }

    func startEditingNick() {
        nickInput = user?.nick ?? ""
        isEditingNick = true
    }

    func cancelEditingNick() {
        isEditingNick = false
        nickInput = ""
    }

    func saveNick() {
        let trimmed = nickInput.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        guard trimmed != user?.nick else {
            isEditingNick = false
            return
        }
        isNickSaving = true
        updateNicknameUseCase.execute(nick: trimmed)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] updatedUser in
                    guard let self else { return }
                    user          = updatedUser
                    isNickSaving  = false
                    isEditingNick = false
                    nickInput     = ""
                },
                onFailure: { [weak self] error in
                    guard let self else { return }
                    isNickSaving  = false
                    errorMessage  = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    func uploadImage(_ data: Data) {
        isImageUploading = true
        uploadProfileImageUseCase.execute(imageData: data)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] updatedUser in
                    guard let self else { return }
                    isImageUploading = false
                    user = updatedUser   // 서버에서 반환된 최신 User로 교체
                },
                onFailure: { [weak self] error in
                    guard let self else { return }
                    isImageUploading = false
                    errorMessage = error.localizedDescription
                }
            )
            .disposed(by: disposeBag)
    }

    // MARK: - Bind

    private func bind() {
        fetchTrigger
            .do(onNext: { [weak self] in
                self?.isLoading = true
                self?.reviewRatings = [:]
            })
            .flatMapLatest { [weak self] _ -> Observable<(User, [Order])> in
                guard let self else { return .empty() }
                return Observable.zip(
                    self.fetchMyProfileUseCase.execute().asObservable(),
                    self.fetchOrderListUseCase.execute().asObservable()
                )
                .catch { [weak self] error in
                    self?.errorMessage = error.localizedDescription
                    return .empty()
                }
            }
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] user, orders in
                guard let self else { return }
                self.user    = user
                self.orders  = orders
                self.isLoading = false
                self.fetchReviewRatings(for: orders)
            })
            .disposed(by: disposeBag)
    }

    /// reviewId가 있는 주문만 상세 조회 → rating 저장
    private func fetchReviewRatings(for orders: [Order]) {
        let requests: [Observable<(String, Int)>] = orders.compactMap { order in
            guard let reviewId = order.review?.reviewId else { return nil }
            return fetchReviewDetailUseCase
                .execute(activityId: order.activity.id, reviewId: reviewId)
                .map { (reviewId, $0.rating) }
                .asObservable()
                .catch { _ in .empty() }
        }
        guard !requests.isEmpty else { return }

        Observable.merge(requests)
            .observe(on: MainScheduler.instance)
            .subscribe(onNext: { [weak self] reviewId, rating in
                self?.reviewRatings[reviewId] = rating
            })
            .disposed(by: disposeBag)
    }
}
