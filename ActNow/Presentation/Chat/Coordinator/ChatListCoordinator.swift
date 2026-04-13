//
//  ChatListCoordinator.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import SwiftUI
import Observation

// MARK: - Destination

enum ChatListDestination: Hashable {
    case chatRoom(roomId: String, opponentId: String, opponentNick: String, opponentProfileImage: String?)
}

// MARK: - Coordinator

@Observable
final class ChatListCoordinator {

    var path = NavigationPath()
    let chatListViewModel: ChatListViewModel

    init() {
        chatListViewModel = AppDIContainer.shared.makeChatListViewModel()
    }

    func pushChatRoom(roomId: String, opponentId: String, opponentNick: String, opponentProfileImage: String?) {
        path.append(ChatListDestination.chatRoom(
            roomId: roomId,
            opponentId: opponentId,
            opponentNick: opponentNick,
            opponentProfileImage: opponentProfileImage
        ))
    }

    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}

// MARK: - CoordinatorView

struct ChatListCoordinatorView: View {

    @State private var coordinator = ChatListCoordinator()

    var body: some View {
        NavigationStack(path: $coordinator.path) {
            ChatListView(viewModel: coordinator.chatListViewModel)
                .navigationDestination(for: ChatListDestination.self) { destination in
                    switch destination {
                    case .chatRoom(let roomId, let opponentId, let opponentNick, let opponentProfileImage):
                        ChatRoomView(
                            viewModel: AppDIContainer.shared.makeChatRoomViewModel(
                                roomId:               roomId,
                                opponentId:           opponentId,
                                opponentNick:         opponentNick,
                                opponentProfileImage: opponentProfileImage
                            )
                        )
                    }
                }
        }
        .environment(coordinator)
        .onChange(of: coordinator.path.count) { _, newCount in
            mainCoordinator.isTabBarHidden = newCount > 0
        }
        .onReceive(NotificationCenter.default.publisher(for: .chatRoomDeeplink)) { notification in
            guard let userInfo = notification.userInfo,
                  let roomId = userInfo["chatRoomId"] as? String else { return }
            // 채팅방 목록에서 상대방 정보를 찾아 이동
            let rooms = coordinator.chatListViewModel.chatRooms
            if let room = rooms.first(where: { $0.id == roomId }) {
                let opponent = coordinator.chatListViewModel.opponent(in: room)
                coordinator.pushChatRoom(
                    roomId: roomId,
                    opponentId: opponent?.id ?? "",
                    opponentNick: opponent?.nick ?? "알 수 없음",
                    opponentProfileImage: opponent?.profileImage
                )
            } else {
                // 채팅방 목록이 아직 로드되지 않은 경우 먼저 갱신
                coordinator.chatListViewModel.onAppear()
            }
        }
    }

    @Environment(MainCoordinator.self) private var mainCoordinator
}
