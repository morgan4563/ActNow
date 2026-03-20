//
//  OrderViewModel.swift
//  ActNow
//

import Foundation
import RxSwift
import iamport_ios

@Observable
final class OrderViewModel {

    // MARK: - UI State

    let activity:     ActivityDetail
    let selectedDate: String
    let selectedTime: String

    private(set) var participantCount:  Int = 1
    private(set) var isCreatingOrder   = false
    private(set) var isValidating      = false
    private(set) var showPaymentSheet  = false
    private(set) var showResult        = false
    private(set) var iamportPayment:   IamportPayment?
    private(set) var orderResult:      OrderDetail?
    private(set) var isSuccess         = false
    var errorMessage: String?

    // MARK: - Computed

    var totalPrice: Int {
        Int(activity.price.final) * participantCount
    }

    var maxParticipants: Int {
        Int(activity.restrictions.maxParticipants)
    }

    // MARK: - Private

    private let disposeBag = DisposeBag()
    private let createOrderUseCase:     CreateOrderUseCase
    private let validatePaymentUseCase: ValidatePaymentUseCase
    private let userRepository:         UserRepository

    // MARK: - Init

    init(
        activity:     ActivityDetail,
        selectedDate: String,
        selectedTime: String,
        createOrderUseCase:     CreateOrderUseCase     = DefaultCreateOrderUseCase(),
        validatePaymentUseCase: ValidatePaymentUseCase = DefaultValidatePaymentUseCase(),
        userRepository:         UserRepository         = DefaultUserRepository()
    ) {
        self.activity               = activity
        self.selectedDate           = selectedDate
        self.selectedTime           = selectedTime
        self.createOrderUseCase     = createOrderUseCase
        self.validatePaymentUseCase = validatePaymentUseCase
        self.userRepository         = userRepository
    }

    // MARK: - Intent (인원 조절)

    func incrementParticipant() {
        guard participantCount < maxParticipants else { return }
        participantCount += 1
    }

    func decrementParticipant() {
        guard participantCount > 1 else { return }
        participantCount -= 1
    }

    // MARK: - Intent (결제 시작)

    func startPayment() {
        isCreatingOrder = true
        errorMessage    = nil

        // 주문 생성 + 구매자 정보 동시 요청 (INICIS는 구매자 정보 필수)
        Single.zip(
            createOrderUseCase.execute(
                activityId:          activity.id,
                reservationItemName: selectedDate,
                reservationItemTime: selectedTime,
                participantCount:    participantCount,
                totalPrice:          totalPrice
            ),
            userRepository.fetchMyProfile()
        )
        .observe(on: MainScheduler.instance)
        .subscribe(
            onSuccess: { [weak self] order, user in
                guard let self else { return }
                isCreatingOrder = false

                // V1 IamportPayment 구성 — init(pg:merchant_uid:amount:)
                
                let payment = IamportPayment(
                    pg:           PG.html5_inicis.makePgRawName(pgId: "INIpayTest"),
                    merchant_uid: order.orderCode,
                    amount:       String(order.totalPrice)
                )
                payment.pay_method  = PayMethod.card.rawValue
                payment.name        = self.activity.title ?? "ActNow 액티비티"
                payment.buyer_name  = user.nick
                payment.buyer_email = user.email
                payment.buyer_tel   = user.phoneNum ?? ""
                payment.app_scheme  = "actnow://"

                iamportPayment   = payment
                showPaymentSheet = true
            },
            onFailure: { [weak self] error in
                self?.isCreatingOrder = false
                self?.errorMessage    = error.localizedDescription
            }
        )
        .disposed(by: disposeBag)
    }

    // MARK: - Intent (iamport V1 결제 결과 처리)

    func handlePaymentResult(_ response: IamportResponse?) {
        showPaymentSheet = false

        // 사용자 취소(nil) → 결과창 없이 OrderConfirmView 복귀, 재시도 가능
        guard let response else { return }

        // ── 디버그 (확인 후 제거) ──────────────────────────────────
        print("💳 [iamport 응답] success     = \(String(describing: response.success))")
        print("💳 [iamport 응답] imp_uid     = \(String(describing: response.imp_uid))")
        print("💳 [iamport 응답] merchant_uid= \(String(describing: response.merchant_uid))")
        print("💳 [iamport 응답] error_msg   = \(String(describing: response.error_msg))")
        // ─────────────────────────────────────────────────────────

        if response.success == true {
            guard let impUid = response.imp_uid,
                  let merchantUid = response.merchant_uid else {
                isSuccess    = false
                errorMessage = "결제 정보가 올바르지 않습니다."
                showResult   = true
                return
            }
            print("💳 [서버검증 요청] imp_uid = \(impUid), merchant_uid = \(merchantUid)")
            isValidating = true
            validatePaymentUseCase.execute(impUid: impUid)
            .observe(on: MainScheduler.instance)
            .subscribe(
                onSuccess: { [weak self] receipt in
                    guard let self else { return }
                    print("💳 [서버검증 성공] payment_id = \(receipt.paymentId)")
                    isValidating = false
                    orderResult  = receipt.orderItem
                    isSuccess    = true
                    showResult   = true
                },
                onFailure: { [weak self] error in
                    guard let self else { return }
                    print("💳 [서버검증 실패] error = \(error)")
                    print("💳 [서버검증 실패] localizedDescription = \(error.localizedDescription)")
                    isValidating = false
                    errorMessage = error.localizedDescription
                    isSuccess    = false
                    showResult   = true
                }
            )
            .disposed(by: disposeBag)

        } else {
            // iamport 자체 결제 실패
            print("💳 [iamport 결제 실패] error_msg = \(response.error_msg ?? "nil")")
            isSuccess    = false
            errorMessage = response.error_msg ?? "결제에 실패했습니다."
            showResult   = true
        }
    }
}
