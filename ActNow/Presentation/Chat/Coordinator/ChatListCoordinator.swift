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
    case chatRoom(roomId: String, opponentNick: String, opponentProfileImage: String?)
}

// MARK: - Coordinator

@Observable
final class ChatListCoordinator {

    var path = NavigationPath()
    let chatListViewModel = ChatListViewModel()

    func pushChatRoom(roomId: String, opponentNick: String, opponentProfileImage: String?) {
        path.append(ChatListDestination.chatRoom(
            roomId: roomId,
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
                    case .chatRoom(let roomId, let opponentNick, let opponentProfileImage):
                        ChatRoomView(
                            viewModel: ChatRoomViewModel(
                                roomId: roomId,
                                opponentNick: opponentNick,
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
    }

    @Environment(MainCoordinator.self) private var mainCoordinator
}
