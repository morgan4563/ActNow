//
//  PaymentRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

/// /v1/payments 경로의 API
protocol PaymentRepository {
    func validate(impUid: String) -> Single<PaymentReceipt>
    func fetchReceipt(orderCode: String) -> Single<Payment>
}

final class DefaultPaymentRepository: PaymentRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/payments/validation

    func validate(impUid: String) -> Single<PaymentReceipt> {
        apiClient.request(
            PaymentRouter.validate(impUid: impUid),
            type: ReceiptOrderResponseDTO.self
        ).map { $0.toDomain() }
    }

    // MARK: - GET /v1/payments/{order_code}

    func fetchReceipt(orderCode: String) -> Single<Payment> {
        apiClient.request(
            PaymentRouter.fetchReceipt(orderCode: orderCode),
            type: PaymentResponseDTO.self
        ).map { $0.toDomain() }
    }
}
