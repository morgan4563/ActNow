//
//  Font+ActNow.swift
//  ActNow
//
//  Created by hyunMac on 3/13/26.
//

import SwiftUI

// MARK: - Font Weight Enums

enum PretendardWeight: String {
    case thin       = "Pretendard-Thin"
    case extraLight = "Pretendard-ExtraLight"
    case light      = "Pretendard-Light"
    case regular    = "Pretendard-Regular"
    case medium     = "Pretendard-Medium"
    case semiBold   = "Pretendard-SemiBold"
    case bold       = "Pretendard-Bold"
    case extraBold  = "Pretendard-ExtraBold"
    case black      = "Pretendard-Black"
}

enum PaperlogyWeight: String {
    case thin       = "Paperlogy-1Thin"
    case extraLight = "Paperlogy-2ExtraLight"
    case light      = "Paperlogy-3Light"
    case regular    = "Paperlogy-4Regular"
    case medium     = "Paperlogy-5Medium"
    case semiBold   = "Paperlogy-6SemiBold"
    case bold       = "Paperlogy-7Bold"
    case extraBold  = "Paperlogy-8ExtraBold"
    case black      = "Paperlogy-9Black"
}

// MARK: - Font Extension

extension Font {
    /// Pretendard 폰트
    /// - Usage: `.font(.pretendard(.semiBold, size: 16))`
    static func pretendard(_ weight: PretendardWeight, size: CGFloat) -> Font {
        .custom(weight.rawValue, size: size)
    }

    /// Paperlogy 폰트
    /// - Usage: `.font(.paperlogy(.bold, size: 24))`
    static func paperlogy(_ weight: PaperlogyWeight, size: CGFloat) -> Font {
        .custom(weight.rawValue, size: size)
    }
}
