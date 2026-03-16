//
//  HomeView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI
import RxCocoa

struct HomeView: View {

    // @Bindable 불필요 — $바인딩 미사용, @Observable 자동 추적
    let viewModel: HomeViewModel

    @Environment(HomeCoordinator.self) private var coordinator

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {

                // MARK: - 상단 네비게이션
                topNavigationBar
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 16)

                // MARK: - 국가 필터
                CountryFilterView(
                    selectedCountry: viewModel.selectedCountry,
                    onSelect: { viewModel.selectCountry($0) }
                )

                // MARK: - 카테고리 필터
                CategoryFilterView(
                    selectedCategory: viewModel.selectedCategory,
                    onSelect: { viewModel.selectCategory($0) }
                )
                .padding(.top, 4)

                // MARK: - NEW 액티비티
                NewActivitySectionView(
                    activities: viewModel.newActivities,
                    onViewAll: {
                        coordinator.pushActivityList(
                            country: viewModel.selectedCountry,
                            category: viewModel.selectedCategory
                        )
                    }
                )
                .padding(.top, 24)

                // MARK: - 액티비티 포스트
                PostListSectionView(
                    posts: viewModel.posts,
                    distanceKM: viewModel.distanceKM,
                    onDistanceChange: { viewModel.changeDistance($0) }
                )
                .padding(.bottom, 32)
            }
        }
        .scrollIndicators(.hidden)
        .navigationBarHidden(true)
        .onAppear {
            viewModel.onAppear()
        }
    }
}

// MARK: - Top Navigation Bar

private extension HomeView {

    var topNavigationBar: some View {
        HStack {
            Text("SESAC ACTIVITY")
                .font(.pretendard(.bold, size: 18))
                .foregroundStyle(Color.blackSeafoam)

            Spacer()

            HStack(spacing: 20) {
                Button {
                    // TODO: - 알림 화면 이동
                } label: {
                    Image(systemName: "bell")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.blackSeafoam)
                }

                Button {
                    coordinator.pushSearch()
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.blackSeafoam)
                }
            }
        }
    }
}

#Preview {
    HomeView(viewModel: HomeViewModel())
}
