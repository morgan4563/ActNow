//
//  HomeCoordinator.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI
import Observation

// MARK: - Destination

enum HomeDestination: Hashable {
    case activityDetail(String)                          // activityId
    case activityList(Country, ActivityCategory?)        // 목록 화면
    case search                                          // 검색 화면
    case postDetail(String)                              // postId
    case postList                                        // 전체 포스트 목록
    case postWrite                                       // 포스트 작성
    case postEdit(String)                                // 포스트 수정 (postId)
    case orderConfirm(String, String, String)            // activityId, selectedDate, selectedTime
    case eventWebView(String)                            // payload value (URL path)
    case reviewList(String)                              // activityId
    case chatRoom(roomId: String, opponentId: String, opponentNick: String, opponentProfileImage: String?)
}

// MARK: - Coordinator

@Observable
final class HomeCoordinator {

    var path = NavigationPath()

    private let container = AppDIContainer.shared

    /// Coordinator가 ViewModel을 소유 — body 재렌더링 시 재생성 방지
    let homeViewModel:   HomeViewModel
    let searchViewModel: SearchViewModel

    /// activityId별 ViewModel 캐시 — push/pop 시 재생성 방지
    private var activityDetailCache: [String: ActivityDetailViewModel] = [:]

    /// (country + category)별 ActivityListViewModel 캐시
    private var activityListCache: [String: ActivityListViewModel] = [:]

    /// postId별 PostDetailViewModel 캐시
    private var postDetailCache: [String: PostDetailViewModel] = [:]

    /// activityId별 ReviewListViewModel 캐시
    private var reviewListCache: [String: ReviewListViewModel] = [:]

    /// 포스트 전체 목록 ViewModel — push/pop 시 재생성 방지
    private(set) var postListViewModel: PostListViewModel

    init() {
        homeViewModel    = container.makeHomeViewModel()
        searchViewModel  = container.makeSearchViewModel()
        postListViewModel = container.makePostListViewModel()
    }

    func orderViewModel(activityId: String, selectedDate: String, selectedTime: String) -> OrderViewModel {
        guard let activity = activityDetailCache[activityId]?.activity else {
            fatalError("ActivityDetail not cached for activityId: \(activityId)")
        }
        // 결제는 매번 새 ViewModel (이전 결제 상태 재사용 방지)
        return container.makeOrderViewModel(activity: activity, selectedDate: selectedDate, selectedTime: selectedTime)
    }

    func activityDetailViewModel(for activityId: String) -> ActivityDetailViewModel {
        if let cached = activityDetailCache[activityId] { return cached }
        let vm = container.makeActivityDetailViewModel(activityId: activityId)
        activityDetailCache[activityId] = vm
        return vm
    }

    func activityListViewModel(for country: Country, category: ActivityCategory?) -> ActivityListViewModel {
        let key = "\(country.rawValue)_\(category?.rawValue ?? "all")"
        if let cached = activityListCache[key] { return cached }
        let vm = container.makeActivityListViewModel(country: country, category: category)
        activityListCache[key] = vm
        return vm
    }

    func pushActivityList(country: Country, category: ActivityCategory?) {
        path.append(HomeDestination.activityList(country, category))
    }

    func postDetailViewModel(for postId: String) -> PostDetailViewModel {
        if let cached = postDetailCache[postId] { return cached }
        let vm = container.makePostDetailViewModel(postId: postId)
        postDetailCache[postId] = vm
        return vm
    }

    func reviewListViewModel(for activityId: String) -> ReviewListViewModel {
        if let cached = reviewListCache[activityId] { return cached }
        let vm = container.makeReviewListViewModel(activityId: activityId)
        reviewListCache[activityId] = vm
        return vm
    }

    func pushPostList() {
        path.append(HomeDestination.postList)
    }

    func pushPostWrite() {
        path.append(HomeDestination.postWrite)
    }

    func pushPostEdit(postId: String) {
        path.append(HomeDestination.postEdit(postId))
    }

    func pushSearch() {
        path.append(HomeDestination.search)
    }

    func pushEventWebView(urlPath: String) {
        path.append(HomeDestination.eventWebView(urlPath))
    }

    func pushPostDetail(postId: String) {
        path.append(HomeDestination.postDetail(postId))
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }

    func popToRoot() {
        path = NavigationPath()
    }
}

// MARK: - CoordinatorView

struct HomeCoordinatorView: View {

    @Bindable var coordinator: HomeCoordinator

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            HomeView(viewModel: coordinator.homeViewModel)
                .navigationDestination(for: HomeDestination.self) { destination in
                    switch destination {
                    case .activityDetail(let activityId):
                        ActivityDetailView(
                            viewModel: coordinator.activityDetailViewModel(for: activityId),
                            onOpenChat: { roomId, opponentId, opponentNick, opponentProfileImage in
                                coordinator.path.append(HomeDestination.chatRoom(
                                    roomId:               roomId,
                                    opponentId:           opponentId,
                                    opponentNick:         opponentNick,
                                    opponentProfileImage: opponentProfileImage
                                ))
                            },
                            onReviewTapped: { coordinator.path.append(HomeDestination.reviewList($0)) },
                            onOrderTapped: { actId, date, time in
                                coordinator.path.append(HomeDestination.orderConfirm(actId, date, time))
                            }
                        )
                    case .activityList(let country, let category):
                        ActivityListView(
                            viewModel: coordinator.activityListViewModel(for: country, category: category),
                            onActivityTapped: { coordinator.path.append(HomeDestination.activityDetail($0)) },
                            onBannerTapped: { coordinator.pushEventWebView(urlPath: $0) }
                        )
                    case .search:
                        SearchView(
                            viewModel: coordinator.searchViewModel,
                            onActivityTapped: { coordinator.path.append(HomeDestination.activityDetail($0)) },
                            onPostTapped: { coordinator.pushPostDetail(postId: $0) }
                        )
                    case .postDetail(let postId):
                        PostDetailView(
                            viewModel: coordinator.postDetailViewModel(for: postId),
                            onPop: { coordinator.pop() },
                            onEditPost: { coordinator.pushPostEdit(postId: $0) },
                            onActivityTapped: { coordinator.path.append(HomeDestination.activityDetail($0)) }
                        )
                    case .postList:
                        PostListView(
                            viewModel: coordinator.postListViewModel,
                            onPostTapped: { coordinator.pushPostDetail(postId: $0) },
                            onWritePost:  { coordinator.pushPostWrite() }
                        )
                    case .postWrite:
                        PostWriteView(
                            viewModel: AppDIContainer.shared.makePostWriteViewModel(),
                            onPop: { coordinator.pop() }
                        )
                    case .postEdit(let postId):
                        PostWriteView(
                            viewModel: coordinator.postDetailViewModel(for: postId).post
                                .map { AppDIContainer.shared.makePostEditViewModel(post: $0) }
                                ?? AppDIContainer.shared.makePostWriteViewModel(),
                            onPop: { coordinator.pop() }
                        )
                    case .orderConfirm(let activityId, let date, let time):
                        OrderConfirmView(
                            viewModel: coordinator.orderViewModel(
                                activityId:   activityId,
                                selectedDate: date,
                                selectedTime: time
                            ),
                            onGoHome: { coordinator.popToRoot() }
                        )
                    case .eventWebView(let urlPath):
                        EventWebView(urlPath: urlPath)
                    case .reviewList(let activityId):
                        ReviewListView(viewModel: coordinator.reviewListViewModel(for: activityId))
                    case .chatRoom(let roomId, let opponentId, let opponentNick, let opponentProfileImage):
                        ChatRoomView(viewModel: AppDIContainer.shared.makeChatRoomViewModel(
                            roomId:               roomId,
                            opponentId:           opponentId,
                            opponentNick:         opponentNick,
                            opponentProfileImage: opponentProfileImage
                        ))
                    }
                }
        }
        .environment(coordinator)
        .onChange(of: coordinator.path.count) { _, newCount in
            mainCoordinator.isTabBarHidden = newCount > 0
        }
    }

    @Environment(MainCoordinator.self) private var mainCoordinator
}
