//
//  ActivityListCardView.swift
//  ActNow
//
//  카테고리 액티비티 섹션 — 풀너비 세로 카드

import SwiftUI
import Kingfisher

struct ActivityListCardView: View {

    let activity: ActivitySummary
    var description: String? = nil
    var onKeepTapped: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            imageSection
            contentSection
                .background(Color.gray15)
        }
        .background(Color.gray15)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}

// MARK: - Image Section

private extension ActivityListCardView {

    var imageSection: some View {
        KFImage(URL(string: activity.thumbnails.first ?? ""))
            .requestModifier(authImageModifier)
            .placeholder { Color.lightSeafoam }
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(maxWidth: .infinity)
            .frame(height: 210)
            .clipped()
            .overlay(alignment: .topLeading)     { keepIndicator }
            .overlay(alignment: .topTrailing)    { locationBadge }
            .overlay(alignment: .bottomLeading)  { tagPromoBadge }
            .overlay(alignment: .bottomTrailing) {
                if activity.isAdvertisement { adBadge }
            }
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

    // 추천 카드와 동일한 스타일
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

    @ViewBuilder
    var tagPromoBadge: some View {
        if let promoText = activity.tags.first {
            HStack(spacing: 5) {
                Image(systemName: "sparkles")
                    .font(.system(size: 10, weight: .semibold))
                Text(promoText)
                    .font(.pretendard(.semiBold, size: 11))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(.ultraThinMaterial, in: Capsule())
            .padding(.leading, 10)
            .padding(.bottom, 10)
        }
    }

    var adBadge: some View {
        HStack(spacing: 3) {
            Image(systemName: "info.circle")
                .font(.system(size: 9))
            Text("광고")
                .font(.pretendard(.medium, size: 10))
        }
        .foregroundStyle(.white.opacity(0.9))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(.black.opacity(0.3), in: Capsule())
        .padding(10)
    }
}

// MARK: - Content Section

private extension ActivityListCardView {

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
        .padding(.bottom, 14)
    }

    var titleRow: some View {
        HStack(spacing: 0) {
            // 타이틀 — 길어지면 ... 축약
            Text(activity.title ?? "")
                .font(.pretendard(.bold, size: 16))
                .foregroundStyle(Color.gray90)
                .lineLimit(1)
                .layoutPriority(0)

            // ❤️ keepCount + 포인트 — 항상 고정, 타이틀보다 우선
            HStack(spacing: 4) {
                Image(.likeFill)
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color.rosyPunch)
                Text("\(activity.keepCount)개")
                    .font(.pretendard(.bold, size: 16))
                    .foregroundStyle(Color.gray90)

                if let point = activity.pointReward, point > 0 {
                    Image(.point)
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Color.blackSeafoam)
                    Text("\(Int(point))P")
                        .font(.pretendard(.bold, size: 16))
                        .foregroundStyle(Color.gray90)
                }
            }
            .layoutPriority(1)
            .padding(.leading, 20)
        }
    }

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
