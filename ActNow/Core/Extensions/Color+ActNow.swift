//
//  Color+ActNow.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import SwiftUI

// MARK: - Brand Colors

extension Color {
    /// #4382AC — 메인 브랜드 컬러
    static let blackSeafoam = Color(hex: "4382AC")
    /// #7AB5DC — 보조 브랜드 컬러
    static let deepSeafoam  = Color(hex: "7AB5DC")
    /// #D6E5EA — 배경/서피스 컬러
    static let lightSeafoam = Color(hex: "D6E5EA")
    /// #F66490 — 좋아요 등 강조 컬러
    static let rosyPunch    = Color(hex: "F66490")
}

// MARK: - Hex 초기화

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red:     Double(r) / 255,
            green:   Double(g) / 255,
            blue:    Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
