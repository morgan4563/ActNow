//
//  SearchActivityCardView.swift
//  ActNow
//
//  검색 결과 — 액티비티 가로 카드

import SwiftUI
import Kingfisher

struct SearchActivityCardView: View {

    let activity: ActivitySummary

    var body: some View {
        HStack(spacing: 12) {
            // 썸네일
            KFImage(URL(string: activity.thumbnails.first ?? ""))
                .requestModifier(authImageModifier)
                .placeholder { Color.lightSeafoam }
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 12))

            // 텍스트 정보
            VStack(alignment: .leading, spacing: 6) {
                // 카테고리 + 국가
                HStack(spacing: 6) {
                    if let category = activity.category {
                        Text(category)
                            .font(.pretendard(.medium, size: 11))
                            .foregroundStyle(Color.deepSeafoam)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(Color.lightSeafoam.opacity(0.4), in: Capsule())
                    }
                    if let country = activity.country {
                        Text(country)
                            .font(.pretendard(.regular, size: 11))
                            .foregroundStyle(Color.gray60)
                    }
                }

                // 제목
                Text(activity.title ?? "")
                    .font(.pretendard(.bold, size: 15))
                    .foregroundStyle(Color.gray90)
                    .lineLimit(1)

                // 가격
                HStack(spacing: 4) {
                    if activity.price.original > activity.price.final {
                        Text(formattedPrice(activity.price.original))
                            .font(.pretendard(.regular, size: 12))
                            .foregroundStyle(Color.gray45)
                            .strikethrough(true, color: Color.gray45)
                    }
                    Text(formattedPrice(activity.price.final))
                        .font(.pretendard(.bold, size: 14))
                        .foregroundStyle(Color.gray90)
                    if activity.price.original > activity.price.final {
                        let pct = Int((1 - activity.price.final / activity.price.original) * 100)
                        Text("\(pct)%")
                            .font(.pretendard(.bold, size: 13))
                            .foregroundStyle(Color.rosyPunch)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.gray45)
        }
        .padding(14)
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    private func formattedPrice(_ price: Double) -> String {
        let f = NumberFormatter(); f.numberStyle = .decimal
        return (f.string(from: NSNumber(value: Int(price))) ?? "\(Int(price))") + "원"
    }
}
