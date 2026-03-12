//
//  OrderRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

/// /v1/orders 경로의 API
protocol OrderRepository {
    func create(body: OrderCreateRequestDTO) -> Single<OrderCreateResult>
    func fetchList() -> Single<[Order]>
}

final class DefaultOrderRepository: OrderRepository {

    private let apiClient: APIClient

    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }

    // MARK: - POST /v1/orders

    func create(body: OrderCreateRequestDTO) -> Single<OrderCreateResult> {
        apiClient.request(OrderRouter.create(body: body), type: OrderCreateResponseDTO.self)
            .map { $0.toDomain() }
    }

    // MARK: - GET /v1/orders

    func fetchList() -> Single<[Order]> {
        apiClient.request(OrderRouter.fetchList, type: OrderListResponseDTO.self)
            .map { dto in dto.data.map { $0.toDomain() } }
    }
}
