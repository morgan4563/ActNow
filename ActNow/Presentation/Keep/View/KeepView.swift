//
//  KeepView.swift
//  ActNow
//

import SwiftUI

struct KeepView: View {

    let viewModel: KeepViewModel

    @Environment(KeepCoordinator.self) private var coordinator

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                modeToggle
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)

                resultSection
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

// MARK: - Navigation

private extension KeepView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("KEEP")
                .font(.paperlogy(.black, size: 18))
                .foregroundStyle(Color.deepSeafoam)
        }
    }
}

// MARK: - Toggle

private extension KeepView {

    var modeToggle: some View {
        HStack(spacing: 8) {
            ForEach([KeepMode.activity, KeepMode.post], id: \.label) { mode in
                let isActive = viewModel.keepMode == mode
                Button {
                    viewModel.switchMode(mode)
                } label: {
                    Text(mode.label)
                        .font(.pretendard(.semiBold, size: 13))
                        .foregroundStyle(isActive ? Color.gray0 : Color.deepSeafoam)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(
                            isActive ? Color.deepSeafoam : Color.clear,
                            in: Capsule()
                        )
                        .overlay(Capsule().strokeBorder(Color.deepSeafoam, lineWidth: 1))
                }
                .animation(.easeInOut(duration: 0.15), value: viewModel.keepMode)
            }
            Spacer()
        }
    }
}

// MARK: - Result Section

private extension KeepView {

    @ViewBuilder
    var resultSection: some View {
        if viewModel.isLoading {
            skeletonList
                .padding(.horizontal, 20)
        } else if viewModel.isEmpty {
            emptyView
                .padding(.horizontal, 20)
        } else {
            switch viewModel.keepMode {
            case .activity:
                activityList
                    .padding(.horizontal, 20)
            case .post:
                postList
            }
        }
    }

    // MARK: 액티비티 찜 목록

    var activityList: some View {
        VStack(spacing: 0) {
            ForEach(Array(viewModel.keptActivities.enumerated()), id: \.element.id) { index, activity in
                Button {
                    coordinator.path.append(KeepDestination.activityDetail(activity.id))
                } label: {
                    ActivityListCardView(
                        activity: activity,
                        onKeepTapped: { viewModel.toggleKeep(activityId: activity.id) }
                    )
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())

                if index < viewModel.keptActivities.count - 1 {
                    Divider()
                        .padding(.vertical, 16)
                }
            }
        }
    }

    // MARK: 게시글 좋아요 목록

    var postList: some View {
        VStack(spacing: 0) {
            ForEach(viewModel.likedPosts) { post in
                PostCardView(
                    post: post,
                    onLikeTapped: { viewModel.toggleLike(postId: post.id) },
                    backgroundColor: Color.gray15
                )
                .contentShape(Rectangle())
                .onTapGesture {
                    coordinator.path.append(KeepDestination.postDetail(post.id))
                }
            }
        }
    }

    // MARK: 상태 뷰

    var emptyView: some View {
        VStack(spacing: 12) {
            Image(viewModel.keepMode == .activity ? .keepEmpty : .likeEmpty)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundStyle(Color.gray30)
            Text(viewModel.keepMode == .activity
                 ? "찜한 액티비티가 없어요."
                 : "좋아요한 게시글이 없어요.")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray60)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    var skeletonList: some View {
        VStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.lightSeafoam.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .frame(height: viewModel.keepMode == .activity ? 300 : 110)
            }
        }
    }
}

// MARK: - Preview Helpers

private extension ActivitySummary {
    static func mock(
        id: String,
        title: String,
        country: String,
        category: String,
        tags: [String] = [],
        originalPrice: Double = 150000,
        finalPrice: Double = 120000,
        keepCount: Int = 42,
        pointReward: Double? = 1200
    ) -> ActivitySummary {
        ActivitySummary(
            id: id,
            title: title,
            country: country,
            category: category,
            thumbnails: [],
            geolocation: ActivityGeolocation(longitude: 126.9, latitude: 37.5),
            price: ActivityPrice(original: originalPrice, final: finalPrice),
            tags: tags,
            pointReward: pointReward,
            isAdvertisement: false,
            isKeep: true,
            keepCount: keepCount
        )
    }
}

private extension PostSummary {
    static func mock(
        id: String,
        title: String,
        content: String,
        category: String = "스키",
        country: String = "Korea"
    ) -> PostSummary {
        PostSummary(
            id: id,
            country: country,
            category: category,
            title: title,
            content: content,
            activity: nil,
            geolocation: PostGeolocation(longitude: 126.9, latitude: 37.5),
            creator: UserSummary(id: "u1", nick: "홍길동", profileImage: nil, introduction: nil),
            files: [],
            isLike: true,
            likeCount: 18,
            createdAt: "2026-03-14T10:00:00.000Z",
            updatedAt: "2026-03-14T10:00:00.000Z"
        )
    }
}

private let mockActivities: [ActivitySummary] = [
    .mock(id: "1", title: "한라산 눈꽃 트레킹",   country: "Korea", category: "트레킹",       tags: ["겨울특가"], keepCount: 128, pointReward: 1500),
    .mock(id: "2", title: "제주 패러글라이딩",    country: "Korea", category: "패러글라이딩", tags: [],          keepCount: 87),
    .mock(id: "3", title: "후지산 스노우보드",    country: "Japan", category: "스노우보드",   tags: ["HOT"],     keepCount: 205, pointReward: 3000),
]

private let mockPosts: [PostSummary] = [
    .mock(id: "p1", title: "겨울 스키 여행 후기",
          content: "정말 환상적인 경험이었습니다. 슬로프도 잘 정비되어 있고 강사분도 친절했어요."),
    .mock(id: "p2", title: "패러글라이딩 도전기",
          content: "생애 첫 패러글라이딩! 하늘을 나는 기분은 말로 표현할 수 없을 정도였습니다."),
]

#Preview("액티비티 찜 목록") {
    NavigationStack {
        KeepView(viewModel: KeepViewModel(previewMode: .activity, activities: mockActivities))
    }
    .environment(KeepCoordinator())
}

#Preview("게시글 좋아요 목록") {
    NavigationStack {
        KeepView(viewModel: KeepViewModel(previewMode: .post, posts: mockPosts))
    }
    .environment(KeepCoordinator())
}

#Preview("빈 상태") {
    NavigationStack {
        KeepView(viewModel: KeepViewModel(previewMode: .activity))
    }
    .environment(KeepCoordinator())
}
