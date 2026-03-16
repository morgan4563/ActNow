//
//  OrderCardView.swift
//  ActNow
//
//  내 액티비티 목록 카드

import SwiftUI
import Kingfisher

struct OrderCardView: View {

    let order: Order
    /// reviewId가 있을 때 fetchDetail로 가져온 rating. nil이면 로딩 중 or 미작성
    let reviewRating: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            orderInfoSection
            Divider()
                .overlay(Color.gray30)
            reviewSection
        }
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Order Info

private extension OrderCardView {

    var orderInfoSection: some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                // 제목
                Text(order.activity.title ?? "")
                    .font(.pretendard(.bold, size: 16))
                    .foregroundStyle(Color.gray90)
                    .lineLimit(1)

                // 날짜·시간 (카테고리)
                Text(formattedDateTime)
                    .font(.pretendard(.regular, size: 13))
                    .foregroundStyle(Color.gray60)

                // 위치 + 금액 + 화살표
                HStack(spacing: 4) {
                    Text(order.activity.country ?? "")
                        .font(.pretendard(.medium, size: 13))
                        .foregroundStyle(Color.gray60)
                    Text(formattedPrice)
                        .font(.pretendard(.semiBold, size: 13))
                        .foregroundStyle(Color.deepSeafoam)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.deepSeafoam)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // 썸네일
            KFImage(URL(string: order.activity.thumbnails.first ?? ""))
                .requestModifier(authImageModifier)
                .placeholder { Color.lightSeafoam }
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 14)
    }
}

// MARK: - Review Section

private extension OrderCardView {

    @ViewBuilder
    var reviewSection: some View {
        let hasReview = order.review?.reviewId != nil

        Group {
            if hasReview, let rating = reviewRating {
                // 리뷰 있음 → 별점 표시
                HStack(spacing: 6) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.rosyPunch)
                    Text(String(format: "%.1f", Double(rating)))
                        .font(.pretendard(.bold, size: 15))
                        .foregroundStyle(Color.gray90)
                }
            } else {
                // 리뷰 없음 → 리뷰 작성 버튼
                Text("리뷰 작성")
                    .font(.pretendard(.medium, size: 14))
                    .foregroundStyle(Color.gray60)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }
}

// MARK: - Helpers

private extension OrderCardView {

    var formattedDateTime: String {
        let datePart = formattedDate(order.reservationItemName)
        let timePart = formattedTime(order.reservationItemTime)
        let category = order.activity.category.map { " (\($0))" } ?? ""
        return "\(datePart) \(timePart)\(category)"
    }

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let str = formatter.string(from: NSNumber(value: order.totalPrice)) ?? "\(order.totalPrice)"
        return "\(str)원"
    }

    func formattedDate(_ raw: String) -> String {
        // "2025-04-21" → "2025년 4월 21일"
        let inputFmt = DateFormatter()
        inputFmt.dateFormat = "yyyy-MM-dd"
        guard let date = inputFmt.date(from: raw) else { return raw }
        let outputFmt = DateFormatter()
        outputFmt.locale = Locale(identifier: "ko_KR")
        outputFmt.dateFormat = "yyyy년 M월 d일"
        return outputFmt.string(from: date)
    }

    func formattedTime(_ raw: String) -> String {
        // "15:00" → "오후 3:00", "09:30" → "오전 9:30"
        let parts = raw.split(separator: ":").compactMap { Int($0) }
        guard parts.count >= 2 else { return raw }
        let hour   = parts[0]
        let minute = parts[1]
        let period = hour < 12 ? "오전" : "오후"
        let h = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour)
        let m = String(format: "%02d", minute)
        return "\(period) \(h):\(m)"
    }
}
