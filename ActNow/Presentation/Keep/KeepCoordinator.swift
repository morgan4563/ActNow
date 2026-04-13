//
//  KeepCoordinator.swift
//  ActNow
//

import SwiftUI
import Observation

// MARK: - Destination

enum KeepDestination: Hashable {
    case activityDetail(String)
    case postDetail(String)
    case chatRoom(roomId: String, opponentId: String, opponentNick: String, opponentProfileImage: String?)
    case reviewList(String)
    case orderConfirm(String, String, String)
}

// MARK: - Coordinator

@Observable
final class KeepCoordinator {
    var path          = NavigationPath()
    let keepViewModel: KeepViewModel

    /// activityId별 ViewModel 캐시 — push/pop 시 재생성 방지, orderConfirm 진입 시 activity 참조용
    private var activityDetailCache: [String: ActivityDetailViewModel] = [:]

    init() {
        keepViewModel = AppDIContainer.shared.makeKeepViewModel()
    }

    func activityDetailViewModel(for activityId: String) -> ActivityDetailViewModel {
        if let cached = activityDetailCache[activityId] { return cached }
        let vm = AppDIContainer.shared.makeActivityDetailViewModel(activityId: activityId)
        activityDetailCache[activityId] = vm
        return vm
    }

    func orderViewModel(activityId: String, selectedDate: String, selectedTime: String) -> OrderViewModel {
        guard let activity = activityDetailCache[activityId]?.activity else {
            fatalError("ActivityDetail not cached for activityId: \(activityId)")
        }
        return AppDIContainer.shared.makeOrderViewModel(activity: activity, selectedDate: selectedDate, selectedTime: selectedTime)
    }
}

// MARK: - CoordinatorView

struct KeepCoordinatorView: View {

    @State private var coordinator = KeepCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            KeepView(viewModel: coordinator.keepViewModel)
                .navigationDestination(for: KeepDestination.self) { destination in
                    switch destination {
                    case .activityDetail(let id):
                        ActivityDetailView(
                            viewModel: coordinator.activityDetailViewModel(for: id),
                            onOpenChat: { roomId, opponentId, opponentNick, opponentProfileImage in
                                coordinator.path.append(KeepDestination.chatRoom(
                                    roomId:               roomId,
                                    opponentId:           opponentId,
                                    opponentNick:         opponentNick,
                                    opponentProfileImage: opponentProfileImage
                                ))
                            },
                            onReviewTapped: { coordinator.path.append(KeepDestination.reviewList($0)) },
                            onOrderTapped: { actId, date, time in
                                coordinator.path.append(KeepDestination.orderConfirm(actId, date, time))
                            }
                        )
                    case .postDetail(let id):
                        PostDetailView(
                            viewModel: AppDIContainer.shared.makePostDetailViewModel(postId: id),
                            onPop: { coordinator.path.removeLast() }
                        )
                    case .chatRoom(let roomId, let opponentId, let opponentNick, let opponentProfileImage):
                        ChatRoomView(viewModel: AppDIContainer.shared.makeChatRoomViewModel(
                            roomId:               roomId,
                            opponentId:           opponentId,
                            opponentNick:         opponentNick,
                            opponentProfileImage: opponentProfileImage
                        ))
                    case .reviewList(let activityId):
                        ReviewListView(viewModel: AppDIContainer.shared.makeReviewListViewModel(activityId: activityId))
                    case .orderConfirm(let activityId, let date, let time):
                        OrderConfirmView(
                            viewModel: coordinator.orderViewModel(
                                activityId:   activityId,
                                selectedDate: date,
                                selectedTime: time
                            ),
                            onGoHome: { coordinator.path = NavigationPath() }
                        )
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
