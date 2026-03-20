//
//  ValidatePaymentUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol ValidatePaymentUseCase {
    func execute(impUid: String) -> Single<PaymentReceipt>
}

final class DefaultValidatePaymentUseCase: ValidatePaymentUseCase {

    private let paymentRepository: PaymentRepository

    init(paymentRepository: PaymentRepository = DefaultPaymentRepository()) {
        self.paymentRepository = paymentRepository
    }

    func execute(impUid: String) -> Single<PaymentReceipt> {
        paymentRepository.validate(impUid: impUid)
    }
}
