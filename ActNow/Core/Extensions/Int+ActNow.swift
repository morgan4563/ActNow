//
//  Int+ActNow.swift
//  ActNow
//

import Foundation

extension Int {
    /// 천 단위 쉼표 포맷 (예: 12000 → "12,000")
    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}
