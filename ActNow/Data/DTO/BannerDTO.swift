//
//  BannerDTO.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import Foundation

// MARK: - GET /v1/banners/main (배너 목록 조회)

struct BannerPayloadDTO: Decodable {
    let type: String
    let value: String

    func toDomain() -> BannerPayload {
        BannerPayload(type: type, value: value)
    }
}

struct BannerResponseDTO: Decodable {
    let name: String
    let imageUrl: String
    let payload: BannerPayloadDTO

    func toDomain() -> Banner {
        Banner(
            name: name,
            imageUrl: imageUrl.absoluteImageURL,
            payload: payload.toDomain()
        )
    }
}

struct BannerListResponseDTO: Decodable {
    let data: [BannerResponseDTO]
}
