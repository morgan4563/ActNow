//
//  OrderRepository.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation
import RxSwift

// MARK: - Protocol

/// /v1/orders 경로의 API
protocol OrderRepository {
    func create(body: OrderCreateRequestDTO) -> Single<OrderCreateResult>
    func fetchList() -> Single<[Order]>
}
