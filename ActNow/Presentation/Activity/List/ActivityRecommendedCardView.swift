//
//  ActivityRecommendedCardView.swift
//  ActNow
//
//  추천 액티비티 섹션 — 가로 스크롤 카드

import SwiftUI
import Kingfisher

struct ActivityRecommendedCardView: View {

    let activity: ActivitySummary
    var description: String? = nil
    var onKeepTapped: (() -> Void)? = nil

    private let cardWidth:   CGFloat = 253
    private let imageWidth:  CGFloat = 233
    private let imageHeight: CGFloat = 120
    private let sidePadding: CGFloat = 10

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            imageSection
                .padding(.top, 6)
            contentSection
        }
        .frame(width: cardWidth)
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Image Section

private extension ActivityRecommendedCardView {

    var imageSection: some View {
        KFImage(URL(string: activity.thumbnails.first ?? ""))
            .requestModifier(authImageModifier)
            .placeholder { Color.lightSeafoam }
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: cardWidth, height: imageHeight)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(Color.lightSeafoam, lineWidth: 4)
            }
            .overlay(alignment: .topLeading)  { keepIndicator }
            .overlay(alignment: .topTrailing) { locationBadge }
    }

    var keepIndicator: some View {
        Button {
            onKeepTapped?()
        } label: {
            Image(activity.isKeep ? .likeFill : .likeEmpty)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(activity.isKeep ? Color.rosyPunch : .white)
                .padding(10)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
    }

    var locationBadge: some View {
        HStack(spacing: 3) {
            Image(systemName: "location.fill")
                .font(.system(size: 8))
            Text(activity.country ?? "")
                .font(.pretendard(.semiBold, size: 10))
        }
        .foregroundStyle(Color.gray0)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.gray90.opacity(0.15), in: Capsule())
        .overlay { Capsule().strokeBorder(Color.gray0.opacity(0.5), lineWidth: 1) }
        .padding(10)
    }
}

// MARK: - Content Section

private extension ActivityRecommendedCardView {

    var contentSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            titleRow

            if let desc = description, !desc.isEmpty {
                Text(desc)
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.gray60)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            priceRow
        }
        .padding(.horizontal, 10)
        .padding(.top, 10)
        .padding(.bottom, 4)
    }

    // MARK: Title Row — 제목 + ❤ keepCount (blackSeafoam)
    var titleRow: some View {
        HStack(spacing: 0) {
            Text(activity.title ?? "")
                .font(.pretendard(.bold, size: 16))
                .foregroundStyle(Color.gray90)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: 4) {
                Image(.likeFill)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color.blackSeafoam)
                Text("\(activity.keepCount)개")
                    .font(.pretendard(.bold, size: 16))
                    .foregroundStyle(Color.gray90)
            }
            .padding(.leading, 10)
        }
    }

    // MARK: Price Row — 원가(gray30 취소선) → 할인가(gray90)  할인율%(blackSeafoam)
    var priceRow: some View {
        HStack(spacing: 5) {
            if activity.price.original > activity.price.final {
                Text(formattedPrice(activity.price.original))
                    .font(.pretendard(.bold, size: 16))
                    .foregroundStyle(Color.gray30)
                    .strikethrough(true, color: Color.gray30)

                Image(systemName: "arrow.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.gray60)
            }

            Text(formattedPrice(activity.price.final))
                .font(.pretendard(.bold, size: 16))
                .foregroundStyle(Color.gray90)

            if activity.price.original > activity.price.final {
                let discount = Int((1 - activity.price.final / activity.price.original) * 100)
                Text("\(discount)%")
                    .font(.pretendard(.bold, size: 16))
                    .foregroundStyle(Color.blackSeafoam)
            }
        }
    }

    func formattedPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let formatted = formatter.string(from: NSNumber(value: Int(price))) ?? "\(Int(price))"
        return "\(formatted)원"
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.gray15.ignoresSafeArea()
        ScrollView(.horizontal) {
            HStack(spacing: 14) {
                ActivityRecommendedCardView(activity: .mock)
                ActivityRecommendedCardView(activity: .mock)
                ActivityRecommendedCardView(activity: .mock)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
        }
    }
}
