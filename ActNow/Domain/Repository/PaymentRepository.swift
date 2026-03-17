//
//  PaymentRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/payments 경로의 API
protocol PaymentRepository {
    func validate(impUid: String) -> Single<PaymentReceipt>
    func fetchReceipt(orderCode: String) -> Single<Payment>
}
