//
//  NewActivitySectionView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

struct NewActivitySectionView: View {

    let activities: [ActivitySummary]
    let onViewAll: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader
                .padding(.horizontal, 20)

            if activities.isEmpty {
                skeletonScrollView
            } else {
                activityScrollView
            }
        }
    }
}

// MARK: - Subviews

private extension NewActivitySectionView {

    var sectionHeader: some View {
        HStack {
            Text("NEW 액티비티")
                .font(.pretendard(.bold, size: 16))

            Spacer()

            Button(action: onViewAll) {
                Text("View All")
                    .font(.pretendard(.regular, size: 13))
                    .foregroundStyle(Color.blackSeafoam)
            }
        }
    }

    var activityScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(activities) { activity in
                    NavigationLink(value: HomeDestination.activityDetail(activity.id)) {
                        ActivityCardView(activity: activity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
    }

    /// API 응답 전 스켈레톤 플레이스홀더
    var skeletonScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.lightSeafoam.opacity(0.5))
                        .frame(width: 280, height: 220)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
    }
}

#Preview {
    NewActivitySectionView(
        activities: [.mock, .mock, .mock],
        onViewAll: {}
    )
}
