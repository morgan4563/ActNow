//
//  PaymentDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - POST /v1/payments/validation (결제 영수증 검증)

struct PaymentValidationRequestDTO: Encodable {
    let imp_uid: String
}

struct ReceiptOrderResponseDTO: Decodable {
    let payment_id: String
    let order_item: OrderResponseDTO
    let createdAt: String
    let updatedAt: String

    func toDomain() -> PaymentReceipt {
        PaymentReceipt(
            paymentId: payment_id,
            orderItem: order_item.toDomain(),
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}

// MARK: - GET /v1/payments/{order_code} (결제 영수증 조회)

struct PaymentResponseDTO: Decodable {
    let imp_uid: String
    let merchant_uid: String
    let pay_method: String?
    let channel: String?
    let pg_provider: String?
    let emb_pg_provider: String?
    let pg_tid: String?
    let pg_id: String?
    let escrow: Bool?
    let apply_num: String?
    let bank_code: String?
    let bank_name: String?
    let card_code: String?
    let card_name: String?
    let card_issuer_code: String?
    let card_issuer_name: String?
    let card_publisher_code: String?
    let card_publisher_name: String?
    let card_quota: Int?
    let card_number: String?
    let card_type: Int?
    let vbank_code: String?
    let vbank_name: String?
    let vbank_num: String?
    let vbank_holder: String?
    let vbank_date: Int?
    let vbank_issued_at: Int?
    let name: String?
    let amount: Int
    let currency: String
    let buyer_name: String?
    let buyer_email: String?
    let buyer_tel: String?
    let buyer_addr: String?
    let buyer_postcode: String?
    let custom_data: String?
    let user_agent: String?
    let status: String
    let startedAt: String?
    let paidAt: String?
    let receipt_url: String?
    let createdAt: String?
    let updatedAt: String?

    func toDomain() -> Payment {
        Payment(
            impUid: imp_uid,
            merchantUid: merchant_uid,
            payMethod: pay_method,
            channel: channel,
            pgProvider: pg_provider,
            embPgProvider: emb_pg_provider,
            pgTid: pg_tid,
            pgId: pg_id,
            escrow: escrow,
            applyNum: apply_num,
            bankCode: bank_code,
            bankName: bank_name,
            cardCode: card_code,
            cardName: card_name,
            cardIssuerCode: card_issuer_code,
            cardIssuerName: card_issuer_name,
            cardPublisherCode: card_publisher_code,
            cardPublisherName: card_publisher_name,
            cardQuota: card_quota,
            cardNumber: card_number,
            cardType: card_type,
            vbankCode: vbank_code,
            vbankName: vbank_name,
            vbankNum: vbank_num,
            vbankHolder: vbank_holder,
            vbankDate: vbank_date,
            vbankIssuedAt: vbank_issued_at,
            name: name,
            amount: amount,
            currency: currency,
            buyerName: buyer_name,
            buyerEmail: buyer_email,
            buyerTel: buyer_tel,
            buyerAddr: buyer_addr,
            buyerPostcode: buyer_postcode,
            customData: custom_data,
            userAgent: user_agent,
            status: status,
            startedAt: startedAt,
            paidAt: paidAt,
            receiptUrl: receipt_url,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
}
