//
//  HomeView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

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

                // MARK: - NEW 액티비티
                NewActivitySectionView(
                    activities: viewModel.newActivities,
                    filterKey: "\(viewModel.selectedCountry.rawValue)-\(viewModel.selectedCategory?.rawValue ?? "all")",
                    onViewAll: {
                        coordinator.pushActivityList(
                            country: viewModel.selectedCountry,
                            category: viewModel.selectedCategory
                        )
                    },
                    onActivityTapped: { coordinator.path.append(HomeDestination.activityDetail($0)) }
                )
                .padding(.top, 16)
                .padding(.bottom, 8)

                // MARK: - 액티비티 포스트
                PostListSectionView(
                    posts: viewModel.posts,
                    onTapPost: { coordinator.pushPostDetail(postId: $0) },
                    onLikeTapped: { viewModel.toggleLike(postId: $0) },
                    onViewAll: { coordinator.pushPostList() }
                )
                .padding(.bottom, 32)
                .background(Color.gray0)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(Color.lightSeafoam)
                        .frame(height: 1)
                }
            }
        }
        .scrollIndicators(.hidden)
        .background(Color.gray15)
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
            Text("ACT NOW")
                .font(.paperlogy(.black, size: 18))
                .foregroundStyle(Color.deepSeafoam)

            Spacer()

            HStack(spacing: 20) {
                Button {
                    // TODO: - 알림 화면 이동
                } label: {
                    Image(.noti)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                        .foregroundStyle(Color.gray75)
                }

                Button {
                    coordinator.pushSearch()
                } label: {
                    Image(.search)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                        .foregroundStyle(Color.gray75)
                }
            }
        }
    }
}

#Preview {
    HomeView(viewModel: AppDIContainer.shared.makeHomeViewModel())
}
