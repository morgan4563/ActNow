//
//  ActivityCardView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI
import Kingfisher

struct ActivityCardView: View {

    let activity: ActivitySummary
    var size: CGFloat = 280
    var gradientStartPoint: UnitPoint = .top

    var body: some View {
        KFImage(URL(string: activity.thumbnails.first ?? ""))
            .requestModifier(authImageModifier)
            .placeholder { Color.lightSeafoam }
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(width: size, height: size)
            .clipped()
            .overlay { gradientOverlay }
            .overlay(alignment: .topLeading) { locationBadge }
            .overlay(alignment: .bottomLeading) { bottomContent }
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.2), radius: 12, x: 0, y: 6)
    }
}

// MARK: - Subviews

private extension ActivityCardView {

    var gradientOverlay: some View {
        LinearGradient(
            colors: [.clear, .black.opacity(0.75)],
            startPoint: gradientStartPoint,
            endPoint: .bottom
        )
    }

    var locationBadge: some View {
        HStack(spacing: 4) {
            Image(systemName: "location.fill")
                .font(.system(size: 9))
            Text(activity.country ?? "")
                .font(.pretendard(.medium, size: 11))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(.ultraThinMaterial, in: Capsule())
        .padding(12)
    }

    var bottomContent: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let title = activity.title {
                Text(title)
                    .font(.paperlogy(.black, size: 22))
                    .foregroundStyle(.white)
                    .lineLimit(2)
            }

            HStack(spacing: 6) {
                Image(.won)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(.white)

                Text(formattedPrice(activity.price.final))
                    .font(.paperlogy(.black, size: 15))
                    .foregroundStyle(.white)
            }
        }
        .padding(14)
    }

    func formattedPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        let formatted = formatter.string(from: NSNumber(value: Int(price))) ?? "\(Int(price))"
        return "\(formatted)원"
    }
}

// MARK: - Preview Mock

#if DEBUG
extension ActivitySummary {
    static let mock = ActivitySummary(
        id: "1",
        title: "겨울 새싹 스키 원정대",
        country: "스위스 융프라우",
        category: "체험",
        thumbnails: [],
        geolocation: ActivityGeolocation(longitude: 7.9, latitude: 46.6),
        price: ActivityPrice(original: 150_000, final: 123_000),
        tags: [],
        pointReward: 1_000,
        isAdvertisement: false,
        isKeep: false,
        keepCount: 0
    )
}
#endif

#Preview {
    ActivityCardView(activity: .mock)
        .padding()
}
