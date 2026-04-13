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
}

// MARK: - Coordinator

@Observable
final class KeepCoordinator {
    var path          = NavigationPath()
    let keepViewModel: KeepViewModel

    init() {
        keepViewModel = AppDIContainer.shared.makeKeepViewModel()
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
                            viewModel: AppDIContainer.shared.makeActivityDetailViewModel(activityId: id),
                            onOpenChat: { roomId, opponentId, opponentNick, opponentProfileImage in
                                coordinator.path.append(KeepDestination.chatRoom(
                                    roomId:               roomId,
                                    opponentId:           opponentId,
                                    opponentNick:         opponentNick,
                                    opponentProfileImage: opponentProfileImage
                                ))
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
