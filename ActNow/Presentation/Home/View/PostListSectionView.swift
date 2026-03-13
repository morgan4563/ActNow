//
//  PostListSectionView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

struct PostListSectionView: View {

    let posts:            [PostSummary]
    let distanceKM:       Double
    let onDistanceChange: (Double) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 16)

            distanceSlider
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

            if posts.isEmpty {
                skeletonView
            } else {
                ForEach(posts) { post in
                    PostCardView(post: post)
                }
            }
        }
    }
}

// MARK: - Subviews

private extension PostListSectionView {

    var sectionHeader: some View {
        HStack {
            Text("액티비티 포스트")
                .font(.pretendard(.bold, size: 16))

            Spacer()

            Button {
                // TODO: - 정렬 옵션 시트
            } label: {
                HStack(spacing: 4) {
                    Text("최신순")
                        .font(.pretendard(.regular, size: 13))
                        .foregroundStyle(Color.primary.opacity(0.7))
                    Image(systemName: "line.3.horizontal.decrease")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.primary.opacity(0.7))
                }
            }
        }
    }

    var distanceSlider: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Distance \(Int(distanceKM))KM")
                .font(.pretendard(.medium, size: 13))
                .foregroundStyle(Color.primary.opacity(0.7))

            Slider(value: Binding(
                get: { distanceKM },
                set: { onDistanceChange($0) }
            ), in: 1...20, step: 1)
            .tint(Color.blackSeafoam)
        }
    }

    var skeletonView: some View {
        VStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { _ in
                skeletonCard
                Divider()
            }
        }
    }

    var skeletonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Creator row skeleton
            HStack(spacing: 10) {
                Circle()
                    .fill(Color.lightSeafoam.opacity(0.5))
                    .frame(width: 36, height: 36)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.lightSeafoam.opacity(0.5))
                    .frame(width: 100, height: 14)
            }
            // Image skeleton
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(maxWidth: .infinity)
                .frame(height: 200)
            // Text skeleton
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(width: 180, height: 14)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(maxWidth: .infinity, maxHeight: 12)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

#Preview {
    ScrollView {
        PostListSectionView(
            posts: [.mock, .mock],
            distanceKM: 3.0,
            onDistanceChange: { _ in }
        )
    }
}
