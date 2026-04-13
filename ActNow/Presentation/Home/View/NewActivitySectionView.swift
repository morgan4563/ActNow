//
//  NewActivitySectionView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

struct NewActivitySectionView: View {

    let activities: [ActivitySummary]
    let filterKey: String          // 국가+카테고리 조합 — 변경 시 carousel 첫 카드로 리셋
    let onViewAll: () -> Void
    var onActivityTapped: ((String) -> Void)? = nil

    @State private var currentId:  String?
    @State private var hasLoaded:  Bool = false  // 로딩 중 vs 실제 빈 결과 구분

    private let centerSize: CGFloat = 300
    private let sideSize: CGFloat   = 260

    /// scrollPosition이 nil을 쓰려 할 때 무시하는 커스텀 Binding
    private var safeScrollBinding: Binding<String?> {
        Binding(
            get: { currentId },
            set: { newId in
                guard let newId else { return }   // nil 무시
                currentId = newId
            }
        )
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeader
                .padding(.horizontal, 20)
                .padding(.top, 8)

            if !hasLoaded {
                skeletonScrollView
            } else if activities.isEmpty {
                emptyView
            } else {
                activityScrollView
            }
        }
        // 최초 로드 및 activities 교체 시 첫 카드 설정 + 로드 완료 표시
        .onChange(of: activities.first?.id) { _, firstId in
            currentId = firstId
            hasLoaded = true
        }
        // 필터 변경 시 first?.id가 동일해도 반드시 첫 카드로 리셋 + 로딩 상태로 전환
        .onChange(of: filterKey) { _, _ in
            hasLoaded = false
            currentId = activities.first?.id
        }
    }
}

// MARK: - Subviews

private extension NewActivitySectionView {

    var sectionHeader: some View {
        HStack {
            Text("NEW 액티비티")
                .font(.pretendard(.bold, size: 14))
                .foregroundStyle(Color.gray90)

            Spacer()

            Button(action: onViewAll) {
                Text("View All")
                    .font(.pretendard(.bold, size: 12))
                    .foregroundStyle(Color.deepSeafoam)
            }
        }
    }

    var activityScrollView: some View {
        let horizontalPadding = (UIScreen.main.bounds.width - centerSize) / 2

        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 0) {
                ForEach(activities) { activity in
                    let isCenter = activity.id == currentId

                    Button {
                        onActivityTapped?(activity.id)
                    } label: {
                        ActivityCardView(
                            activity: activity,
                            size: isCenter ? centerSize : sideSize,
                            gradientStartPoint: isCenter ? .center : .top
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.black.opacity(isCenter ? 0 : 0.35))
                        )
                        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: currentId)
                    }
                    .buttonStyle(.plain)
                    .frame(width: centerSize, height: centerSize, alignment: .center)
                    .id(activity.id)
                }
            }
            .scrollTargetLayout()
        }
        .contentMargins(.horizontal, horizontalPadding, for: .scrollContent)
        .contentMargins(.bottom, 30, for: .scrollContent)   // shadow 하단 여백
        .scrollTargetBehavior(.viewAligned)
        .scrollPosition(id: safeScrollBinding)
        .frame(height: centerSize + 30)
    }

    var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "figure.outdoor.cycle")
                .font(.system(size: 44))
                .foregroundStyle(Color.lightSeafoam)
            Text("등록된 액티비티가 없어요")
                .font(.pretendard(.semiBold, size: 15))
                .foregroundStyle(Color.gray60)
            Text("다른 국가나 카테고리를 선택해보세요")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray45)
        }
        .frame(maxWidth: .infinity)
        .frame(height: centerSize)
        .padding(.bottom, 30)
    }

    /// API 응답 전 스켈레톤 플레이스홀더
    var skeletonScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.lightSeafoam.opacity(0.5))
                        .frame(width: centerSize, height: centerSize)
                }
            }
            .padding(.horizontal, 20)
        }
    }
}

#Preview {
    NewActivitySectionView(
        activities: [.mock, .mock, .mock],
        filterKey: "preview",
        onViewAll: {}
    )
}
