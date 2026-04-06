//
//  Image+ActNow.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

// MARK: - ActNowImage

/// Assets.xcassets에 등록된 커스텀 이미지 에셋
/// Figma export 형식 "Property 1=Name" → 타입 안전 enum으로 래핑
enum ActNowImage: String {

    // MARK: Icon
    case chevron        = "Property 1=Chevron"
    case likeEmpty      = "Property 1=Like_Empty"
    case likeFill       = "Property 1=Like_Fill"
    case keepEmpty      = "Property 1=Keep_Empty"
    case keepFill       = "Property 1=Keep_Fill"
    case hot            = "Property 1=Hot"
    case new            = "Property 1=New"
    case search         = "Property 1=Search"
    case magnifierEmpty = "Property 1=Magnifier_Empty"
    case magnifierFill  = "Property 1=Magnifier_Fill"
    case noti           = "Property 1=Noti"
    case notice         = "Property 1=Notice"
    case buy            = "Property 1=Buy"
    case won            = "Property 1=Won"
    case point          = "Property 1=Point"
    case location       = "Property 1=Location"
    case distance       = "Property 1=Distance"
    case camera         = "Property 1=Camera"
    case sort           = "Property 1=Sort"
    case setting        = "Property 1=Setting"
    case message        = "Property 1=Message"
    case starFill       = "Property 1=Star_Fill"

    // MARK: Flag
    case korea          = "Property 1=Korea"
    case japan          = "Property 1=Japan"
    case philippines    = "Property 1=Philippines"
    case thailand       = "Property 1=Thailand"
    case taiwan         = "Property 1=Taiwan"
    case argentina      = "Property 1=Argentina"
    case australia      = "Property 1=Australia"

    // MARK: TabBar
    case homeFill       = "Property 1=Home_Fill"
    case homeEmpty      = "Property 1=Home_Empty"
    case profileFill    = "Property 1=Profile_Fill"
    case profileEmpty   = "Property 1=Profile_Empty"

    // MARK: Limit
    case age            = "Property 1=Age"
    case height         = "Property 1=Height"
    case people         = "Property 1=People"
}

// MARK: - Image Extension

extension Image {
    init(_ asset: ActNowImage) {
        self.init(asset.rawValue)
    }
}
