//
//  CreateOrderUseCase.swift
//  ActNow
//

import Foundation
import RxSwift

protocol CreateOrderUseCase {
    func execute(
        activityId:          String,
        reservationItemName: String,
        reservationItemTime: String,
        participantCount:    Int,
        totalPrice:          Int
    ) -> Single<OrderCreateResult>
}

final class DefaultCreateOrderUseCase: CreateOrderUseCase {

    private let orderRepository: OrderRepository

    init(orderRepository: OrderRepository = DefaultOrderRepository()) {
        self.orderRepository = orderRepository
    }

    func execute(
        activityId:          String,
        reservationItemName: String,
        reservationItemTime: String,
        participantCount:    Int,
        totalPrice:          Int
    ) -> Single<OrderCreateResult> {
        let body = OrderCreateRequestDTO(
            activity_id:           activityId,
            reservation_item_name: reservationItemName,
            reservation_item_time: reservationItemTime,
            participant_count:     participantCount,
            total_price:           totalPrice
        )
        return orderRepository.create(body: body)
    }
}
