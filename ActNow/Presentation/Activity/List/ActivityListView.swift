//
//  ActivityListView.swift
//  ActNow
//

import SwiftUI

struct ActivityListView: View {

    let viewModel: ActivityListViewModel
    var onActivityTapped: ((String) -> Void)? = nil
    var onBannerTapped: ((String) -> Void)? = nil   // urlPath

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: - 배너 캐러셀
                if viewModel.banners.isEmpty {
                    BannerCarouselSkeletonView()
                } else {
                    BannerCarouselView(banners: viewModel.banners) { banner in
                        if banner.payload.type == "WEBVIEW" {
                            onBannerTapped?(banner.payload.value)
                        }
                    }
                }

                // MARK: - 추천 액티비티 (가로 스크롤)
                recommendedSection
                    .padding(.top, 16)

                // MARK: - 카테고리 액티비티 (세로 목록)
                categorySection
                    .padding(.top, 16)
                    .padding(.bottom, 32)
            }
        }
        .scrollIndicators(.hidden)
        .background(Color.gray15)
        .toolbar { navigationTitle }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
    }
}

// MARK: - Navigation Title

private extension ActivityListView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text(viewModel.category?.displayTitle ?? "ALL")
                .font(.paperlogy(.black, size: 18))
                .foregroundStyle(Color.deepSeafoam)
        }
    }
}

// MARK: - 추천 액티비티 섹션

private extension ActivityListView {

    var recommendedSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            // 텍스트 — gray15 배경 위 (컨테이너 바깥)
            Text("추천 액티비티")
                .font(.pretendard(.bold, size: 14))
                .foregroundStyle(Color.gray90)
                .padding(.horizontal, 20)

            // 카드 컨테이너 — gray0 배경 + 상하 LightSeafoam 테두리
            recommendedCardsContainer
        }
    }

    var recommendedCardsContainer: some View {
        Group {
            if viewModel.isLoading && viewModel.recommendedActivities.isEmpty {
                recommendedSkeletonScrollView
            } else {
                recommendedScrollView
            }
        }
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.gray0)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.lightSeafoam)
                .frame(height: 1)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.lightSeafoam)
                .frame(height: 1)
        }
    }

    var recommendedScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(viewModel.recommendedActivities) { activity in
                    Button {
                        onActivityTapped?(activity.id)
                    } label: {
                        ActivityRecommendedCardView(
                            activity: activity,
                            description: viewModel.activityDescriptions[activity.id],
                            onKeepTapped: { viewModel.toggleKeep(activityId: activity.id) }
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
    }

    var recommendedSkeletonScrollView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 14) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.lightSeafoam.opacity(0.5))
                        .frame(width: 220, height: 300)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
    }
}

// MARK: - 카테고리 액티비티 섹션

private extension ActivityListView {

    @ViewBuilder
    var categorySection: some View {
        if !viewModel.categoryActivities.isEmpty {
            VStack(alignment: .leading, spacing: 16) {
                Text("\(viewModel.category?.rawValue ?? "전체") 액티비티")
                    .font(.pretendard(.bold, size: 14))
                    .foregroundStyle(Color.gray90)
                    .padding(.horizontal, 20)

                if viewModel.isLoading && viewModel.categoryActivities.isEmpty {
                    categorySkeletonView
                } else {
                    VStack(spacing: 0) {
                        ForEach(Array(viewModel.categoryActivities.enumerated()), id: \.element.id) { index, activity in
                            Button {
                                onActivityTapped?(activity.id)
                            } label: {
                                ActivityListCardView(
                                    activity: activity,
                                    description: viewModel.activityDescriptions[activity.id],
                                    onKeepTapped: { viewModel.toggleKeep(activityId: activity.id) }
                                )
                            }
                            .buttonStyle(.plain)

                            if index < viewModel.categoryActivities.count - 1 {
                                Rectangle()
                                    .fill(Color.gray30)
                                    .frame(height: 1)
                                    .padding(.top, 4)
                                    .padding(.bottom, 18)
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
        }
    }

    var categorySkeletonView: some View {
        VStack(spacing: 16) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.lightSeafoam.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .frame(height: 300)
            }
        }
        .padding(.horizontal, 20)
    }
}
