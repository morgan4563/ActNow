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

// MARK: - GrayScale

extension Color {
    /// #FFFFFF  rgb(255,255,255)
    static let gray0   = Color(hex: "FFFFFF")
    /// #F9F9F9  rgb(249,249,249)
    static let gray15  = Color(hex: "F9F9F9")
    /// #EAEAEA  rgb(234,234,234)
    static let gray30  = Color(hex: "EAEAEA")
    /// #D8D6D7  rgb(216,214,215)
    static let gray45  = Color(hex: "D8D6D7")
    /// #ABABAE  rgb(171,171,174)
    static let gray60  = Color(hex: "ABABAE")
    /// #6A6A6E  rgb(106,106,110)
    static let gray75  = Color(hex: "6A6A6E")
    /// #434347  rgb(67,67,71)
    static let gray90  = Color(hex: "434347")
    /// #0B0B0B  rgb(11,11,11)
    static let gray100 = Color(hex: "0B0B0B")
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
