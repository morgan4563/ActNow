//
//  ChatListView.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import SwiftUI
import Kingfisher

struct ChatListView: View {

    @Bindable var viewModel: ChatListViewModel
    @Environment(ChatListCoordinator.self) private var coordinator

    var body: some View {
        VStack(spacing: 0) {
            // MARK: - 상단 헤더
            chatListHeader

            // MARK: - 본문
            Group {
                if viewModel.isLoading && viewModel.chatRooms.isEmpty {
                    loadingView
                } else if viewModel.chatRooms.isEmpty {
                    emptyView
                } else {
                    chatRoomList
                }
            }
        }
        .background(Color.gray15)
        .navigationBarHidden(true)
        .onAppear { viewModel.onAppear() }
    }

    // MARK: - 상단 헤더

    private var chatListHeader: some View {
        HStack {
            Text("CHAT")
                .font(.paperlogy(.black, size: 18))
                .foregroundStyle(Color.deepSeafoam)
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
        .padding(.bottom, 12)
        .background(Color.gray0)
        .overlay(alignment: .bottom) { Divider() }
    }

    // MARK: - 채팅방 목록

    private var chatRoomList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(viewModel.chatRooms) { room in
                    chatRoomRow(room: room)
                        .onTapGesture {
                            let opponent = viewModel.opponent(in: room)
                            coordinator.pushChatRoom(
                                roomId: room.id,
                                opponentId: opponent?.id ?? "",
                                opponentNick: opponent?.nick ?? "알 수 없음",
                                opponentProfileImage: opponent?.profileImage
                            )
                        }
                }
            }
            .padding(.top, 4)
        }
        .scrollIndicators(.hidden)
        .refreshable { viewModel.refresh() }
    }

    // MARK: - 채팅방 Row

    private func chatRoomRow(room: ChatRoom) -> some View {
        let opponent = viewModel.opponent(in: room)

        return HStack(spacing: 12) {
            // 프로필 이미지
            profileImage(url: opponent?.profileImage)

            // 닉네임 + 마지막 메시지
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(opponent?.nick ?? "알 수 없음")
                        .font(.pretendard(.semiBold, size: 15))
                        .foregroundStyle(Color.gray90)

                    Spacer()

                    // 마지막 메시지 시간
                    if let lastChat = room.lastChat {
                        Text(formatDate(lastChat.createdAt))
                            .font(.pretendard(.regular, size: 11))
                            .foregroundStyle(Color.gray60)
                    }
                }

                Text(room.lastChat?.displayContent ?? "대화를 시작해보세요")
                    .font(.pretendard(.regular, size: 13))
                    .foregroundStyle(
                        room.lastChat != nil ? Color.gray60 : Color.gray45
                    )
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.gray0)
    }

    // MARK: - 프로필 이미지

    private func profileImage(url: String?) -> some View {
        Group {
            if let urlString = url, let imageUrl = URL(string: urlString) {
                KFImage(imageUrl)
                    .requestModifier(authImageModifier)
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundStyle(Color.gray45)
            }
        }
        .frame(width: 48, height: 48)
        .clipShape(Circle())
    }

    // MARK: - 로딩 화면

    private var loadingView: some View {
        VStack {
            Spacer()
            ProgressView()
                .tint(Color.blackSeafoam)
            Text("채팅방을 불러오는 중...")
                .font(.pretendard(.regular, size: 14))
                .foregroundStyle(Color.gray60)
                .padding(.top, 8)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 빈 화면

    private var emptyView: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "bubble.left")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Color.gray45)
            Text("아직 채팅 내역이 없어요")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray60)
            Text("액티비티 상세에서 채팅을 시작해보세요")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray45)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - 날짜 포맷

    private func formatDate(_ dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: dateString) else { return "" }

        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "a h:mm"
            timeFormatter.locale = Locale(identifier: "ko_KR")
            return timeFormatter.string(from: date)
        } else if calendar.isDateInYesterday(date) {
            return "어제"
        } else {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "M월 d일"
            dateFormatter.locale = Locale(identifier: "ko_KR")
            return dateFormatter.string(from: date)
        }
    }
}
