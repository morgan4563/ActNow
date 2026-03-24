//
//  ChatRoomView.swift
//  ActNow
//
//  Created by hyunMac on 3/23/26.
//

import SwiftUI
import PhotosUI
import Kingfisher

struct ChatRoomView: View {

    @Bindable var viewModel: ChatRoomViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var selectedPhotos: [PhotosPickerItem] = []
    @State private var showPhotoPicker = false

    var body: some View {
        VStack(spacing: 0) {
            chatNavBar
            chatMessages
            Divider()
            messageInputBar
        }
        .navigationBarHidden(true)
        .photosPicker(
            isPresented: $showPhotoPicker,
            selection: $selectedPhotos,
            maxSelectionCount: 5,
            matching: .images
        )
        .onChange(of: selectedPhotos) { _, items in
            guard !items.isEmpty else { return }
            Task {
                await handleSelectedPhotos(items)
                selectedPhotos = []
            }
        }
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
    }

    // MARK: - 커스텀 네비게이션 바

    private var chatNavBar: some View {
        ZStack {
            // 타이틀
            Text(viewModel.opponentNick)
                .font(.pretendard(.semiBold, size: 16))
                .foregroundStyle(Color.gray90)

            // 백 버튼
            HStack {
                Button { dismiss() } label: {
                    Image(.chevron)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(Color.gray90)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 28)
        .padding(.vertical, 8)
        .overlay(alignment: .bottom) {
            Divider()
        }
    }

    // MARK: - 채팅 메시지 영역

    private var chatMessages: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(Array(viewModel.messages.enumerated()), id: \.element.id) { index, message in
                        let isMe = message.sender.id == viewModel.myUserId
                        let showDate = shouldShowDateSeparator(at: index)
                        let showProfile = shouldShowProfile(at: index)
                        let showTime = shouldShowTime(at: index)
                        let senderChanged = isSenderChanged(at: index)

                        VStack(spacing: 0) {
                            if showDate {
                                dateSeparator(dateString: message.createdAt)
                                    .padding(.vertical, 16)
                            }

                            if isMe {
                                myMessageBubble(message: message, showTime: showTime)
                            } else {
                                opponentMessageBubble(
                                    message: message,
                                    showProfile: showProfile,
                                    showTime: showTime
                                )
                            }
                        }
                        .padding(.top, senderChanged && index > 0 ? 4 : 0)
                        .id(message.id)
                    }
                }
                .padding(.vertical, 8)
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                if let lastId = viewModel.messages.last?.id {
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo(lastId, anchor: .bottom)
                    }
                }
            }
        }
    }

    // MARK: - 내 메시지 (오른쪽)

    private func myMessageBubble(message: ChatMessage, showTime: Bool) -> some View {
        HStack(alignment: .bottom, spacing: 4) {
            Spacer(minLength: 60)

            if showTime {
                Text(formatTime(message.createdAt))
                    .font(.pretendard(.regular, size: 10))
                    .foregroundStyle(Color.gray60)
            }

            VStack(alignment: .trailing, spacing: 4) {
                if message.hasTextContent {
                    Text(message.content)
                        .font(.pretendard(.regular, size: 14))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color.blackSeafoam)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                }

                if !message.files.isEmpty {
                    fileGrid(files: message.files)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 2)
    }

    // MARK: - 상대방 메시지 (왼쪽)

    private func opponentMessageBubble(
        message: ChatMessage,
        showProfile: Bool,
        showTime: Bool
    ) -> some View {
        HStack(alignment: .top, spacing: 8) {
            // 프로필 이미지 (연속 메시지면 숨김, 자리만 유지)
            if showProfile {
                opponentProfileImage
            } else {
                Color.clear.frame(width: 36, height: 36)
            }

            VStack(alignment: .leading, spacing: 2) {
                if showProfile {
                    Text(viewModel.opponentNick)
                        .font(.pretendard(.semiBold, size: 12))
                        .foregroundStyle(Color.gray75)
                }

                HStack(alignment: .bottom, spacing: 4) {
                    VStack(alignment: .leading, spacing: 4) {
                        if message.hasTextContent {
                            Text(message.content)
                                .font(.pretendard(.regular, size: 14))
                                .foregroundStyle(Color.gray100)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.gray15)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }

                        if !message.files.isEmpty {
                            fileGrid(files: message.files)
                        }
                    }

                    if showTime {
                        Text(formatTime(message.createdAt))
                            .font(.pretendard(.regular, size: 10))
                            .foregroundStyle(Color.gray60)
                    }
                }
            }

            Spacer(minLength: 60)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 2)
    }

    // MARK: - 상대 프로필 이미지

    private var opponentProfileImage: some View {
        Group {
            if let urlString = viewModel.opponentProfileImage,
               let imageUrl = URL(string: urlString) {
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
        .frame(width: 36, height: 36)
        .clipShape(Circle())
    }

    // MARK: - 파일 그리드 (이미지/PDF)

    private func fileGrid(files: [String]) -> some View {
        let imageFiles = files.filter { !$0.hasSuffix(".pdf") }
        let pdfFiles = files.filter { $0.hasSuffix(".pdf") }
        let maxWidth = UIScreen.main.bounds.width * 0.5

        return VStack(alignment: .leading, spacing: 4) {
            if !imageFiles.isEmpty {
                imageGrid(images: imageFiles, maxWidth: maxWidth)
            }
            ForEach(pdfFiles, id: \.self) { file in
                pdfFileView(fileName: file)
            }
        }
    }

    /// 이미지 그리드 레이아웃
    /// 1장: 원본 비율 유지, 최대 너비 3/4
    /// 2장: 2열 정사각형
    /// 3장: 2열 — 위 2개 정사각형 + 아래 1개 너비 2배
    /// 4장: 2×2 정사각형
    /// 5장: 4장만 보여주고 마지막에 "+1" 오버레이
    private func imageGrid(images: [String], maxWidth: CGFloat) -> some View {
        let spacing: CGFloat = 4
        let halfWidth = (maxWidth - spacing) / 2

        return Group {
            switch images.count {
            case 1:
                // 1장: 비율 유지, 최대 너비 3/4
                singleImageView(file: images[0], maxWidth: maxWidth)

            case 2:
                // 2장: 가로 2열 정사각형
                HStack(spacing: spacing) {
                    squareImageView(file: images[0], size: halfWidth)
                    squareImageView(file: images[1], size: halfWidth)
                }

            case 3:
                // 3장: 위 2개 정사각형 + 아래 1개 전체 너비
                VStack(spacing: spacing) {
                    HStack(spacing: spacing) {
                        squareImageView(file: images[0], size: halfWidth)
                        squareImageView(file: images[1], size: halfWidth)
                    }
                    wideImageView(file: images[2], width: maxWidth, height: halfWidth)
                }

            case 4:
                // 4장: 2×2 정사각형
                VStack(spacing: spacing) {
                    HStack(spacing: spacing) {
                        squareImageView(file: images[0], size: halfWidth)
                        squareImageView(file: images[1], size: halfWidth)
                    }
                    HStack(spacing: spacing) {
                        squareImageView(file: images[2], size: halfWidth)
                        squareImageView(file: images[3], size: halfWidth)
                    }
                }

            default:
                // 5장 이상: 4장 표시 + 마지막에 "+N" 오버레이
                let extraCount = images.count - 4
                VStack(spacing: spacing) {
                    HStack(spacing: spacing) {
                        squareImageView(file: images[0], size: halfWidth)
                        squareImageView(file: images[1], size: halfWidth)
                    }
                    HStack(spacing: spacing) {
                        squareImageView(file: images[2], size: halfWidth)

                        // 4번째 이미지 + 오버레이
                        ZStack {
                            squareImageView(file: images[3], size: halfWidth)
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.black.opacity(0.5))
                                .frame(width: halfWidth, height: halfWidth)
                            Text("+\(extraCount)")
                                .font(.pretendard(.bold, size: 22))
                                .foregroundStyle(.white)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: maxWidth)
    }

    /// 1장: 원본 비율 유지
    private func singleImageView(file: String, maxWidth: CGFloat) -> some View {
        KFImage(URL(string: file.absoluteImageURL))
            .requestModifier(authImageModifier)
            .resizable()
            .scaledToFit()
            .frame(maxWidth: maxWidth)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    /// 정사각형 이미지
    private func squareImageView(file: String, size: CGFloat) -> some View {
        KFImage(URL(string: file.absoluteImageURL))
            .requestModifier(authImageModifier)
            .resizable()
            .scaledToFill()
            .frame(width: size, height: size)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    /// 와이드 이미지 (3장일 때 하단)
    private func wideImageView(file: String, width: CGFloat, height: CGFloat) -> some View {
        KFImage(URL(string: file.absoluteImageURL))
            .requestModifier(authImageModifier)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }

    private func pdfFileView(fileName: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "doc.fill")
                .foregroundStyle(Color.blackSeafoam)
            Text(URL(string: fileName)?.lastPathComponent ?? "PDF 파일")
                .font(.pretendard(.regular, size: 12))
                .foregroundStyle(Color.gray75)
                .lineLimit(1)
        }
        .padding(10)
        .background(Color.gray15)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - 날짜 구분선

    private func dateSeparator(dateString: String) -> some View {
        Text(formatDateSeparator(dateString))
            .font(.pretendard(.medium, size: 12))
            .foregroundStyle(Color.gray60)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .background(Color.gray30.opacity(0.6))
            .clipShape(Capsule())
    }

    // MARK: - 메시지 입력 바

    private var messageInputBar: some View {
        VStack(spacing: 0) {
            // 선택된 이미지 프리뷰
            if !viewModel.pendingImages.isEmpty {
                selectedImagesPreview
            }

            HStack(alignment: .bottom, spacing: 8) {
                // 사진 첨부 버튼
                Button {
                    showPhotoPicker = true
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.gray60)
                        .frame(width: 36, height: 36)
                }

                // 텍스트 입력
                TextField("메시지를 입력하세요", text: $viewModel.messageText, axis: .vertical)
                    .font(.pretendard(.regular, size: 14))
                    .lineLimit(1...5)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.gray15)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                // 전송 버튼
                Button {
                    if !viewModel.pendingImages.isEmpty {
                        viewModel.sendPendingImages()
                    } else {
                        viewModel.sendMessage()
                    }
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(canSend ? Color.blackSeafoam : Color.gray45)
                }
                .disabled(!canSend)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
    }

    private var canSend: Bool {
        !viewModel.pendingImages.isEmpty
        || !viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - 선택된 이미지 프리뷰

    private var selectedImagesPreview: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Array(viewModel.pendingImages.enumerated()), id: \.offset) { index, imageData in
                    ZStack(alignment: .topTrailing) {
                        if let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 72, height: 72)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                        }

                        // 삭제 버튼
                        Button {
                            viewModel.removePendingImage(at: index)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 18))
                                .foregroundStyle(.white)
                                .background(Circle().fill(Color.black.opacity(0.5)))
                        }
                        .offset(x: 4, y: -4)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
        .background(Color.gray15.opacity(0.5))
    }

    // MARK: - 사진 선택 처리

    private func handleSelectedPhotos(_ items: [PhotosPickerItem]) async {
        var imageDataList: [Data] = []

        for item in items {
            guard let data = try? await item.loadTransferable(type: Data.self) else { continue }

            // 5MB 제한 체크
            guard data.count <= 5 * 1024 * 1024 else { continue }

            imageDataList.append(data)
        }

        await MainActor.run {
            // 기존 + 새로 선택한 합쳐서 최대 5장 제한
            let remaining = 5 - viewModel.pendingImages.count
            let toAdd = Array(imageDataList.prefix(remaining))
            viewModel.pendingImages.append(contentsOf: toAdd)
        }
    }

    // MARK: - 날짜/시간 표시 로직

    /// 날짜 구분선 표시 여부 (이전 메시지와 날짜가 다르면 표시)
    private func shouldShowDateSeparator(at index: Int) -> Bool {
        guard index > 0 else { return true }
        let current = viewModel.messages[index].createdAt
        let previous = viewModel.messages[index - 1].createdAt
        return !isSameDay(current, previous)
    }

    /// 프로필 표시 여부 (상대방의 연속 메시지면 프로필 숨김)
    private func shouldShowProfile(at index: Int) -> Bool {
        let message = viewModel.messages[index]
        guard message.sender.id != viewModel.myUserId else { return false }
        guard index > 0 else { return true }
        let previous = viewModel.messages[index - 1]
        // 이전 메시지가 같은 사람이고 같은 날짜면 프로필 숨김
        return previous.sender.id != message.sender.id || !isSameDay(message.createdAt, previous.createdAt)
    }

    /// 시간 표시 여부 (다음 메시지와 같은 분이면 숨김 — 마지막 메시지만 시간 표시)
    private func shouldShowTime(at index: Int) -> Bool {
        let messages = viewModel.messages
        guard index < messages.count - 1 else { return true }
        let current = messages[index]
        let next = messages[index + 1]
        // 다음 메시지가 같은 사람이고 같은 분이면 시간 숨김
        return current.sender.id != next.sender.id || !isSameMinute(current.createdAt, next.createdAt)
    }

    /// 이전 메시지와 발신자가 다른지 (내 메시지 ↔ 상대 메시지 전환 시점)
    private func isSenderChanged(at index: Int) -> Bool {
        guard index > 0 else { return false }
        let current = viewModel.messages[index].sender.id
        let previous = viewModel.messages[index - 1].sender.id
        return current != previous
    }

    // MARK: - Date Helpers

    private func parseDate(_ dateString: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.date(from: dateString)
    }

    private func isSameDay(_ a: String, _ b: String) -> Bool {
        guard let dateA = parseDate(a), let dateB = parseDate(b) else { return false }
        return Calendar.current.isDate(dateA, inSameDayAs: dateB)
    }

    private func isSameMinute(_ a: String, _ b: String) -> Bool {
        guard let dateA = parseDate(a), let dateB = parseDate(b) else { return false }
        let cal = Calendar.current
        return cal.component(.year, from: dateA) == cal.component(.year, from: dateB)
            && cal.component(.month, from: dateA) == cal.component(.month, from: dateB)
            && cal.component(.day, from: dateA) == cal.component(.day, from: dateB)
            && cal.component(.hour, from: dateA) == cal.component(.hour, from: dateB)
            && cal.component(.minute, from: dateA) == cal.component(.minute, from: dateB)
    }

    private func formatTime(_ dateString: String) -> String {
        guard let date = parseDate(dateString) else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "a h:mm"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }

    private func formatDateSeparator(_ dateString: String) -> String {
        guard let date = parseDate(dateString) else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy년 M월 d일 EEEE"
        formatter.locale = Locale(identifier: "ko_KR")
        return formatter.string(from: date)
    }
}
