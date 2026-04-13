//
//  FetchOrderListUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol FetchOrderListUseCase {
    func execute() -> Single<[Order]>
}

final class DefaultFetchOrderListUseCase: FetchOrderListUseCase {

    private let orderRepository: OrderRepository

    init(orderRepository: OrderRepository = DefaultOrderRepository()) {
        self.orderRepository = orderRepository
    }

    func execute() -> Single<[Order]> {
        orderRepository.fetchList()
    }
}
