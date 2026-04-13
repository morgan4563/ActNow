//
//  PostDetailView.swift
//  ActNow
//

import SwiftUI
import Kingfisher

struct PostDetailView: View {

    let viewModel: PostDetailViewModel

    /// 뒤로가기 (삭제 후 자동 pop 등)
    var onPop: (() -> Void)? = nil
    /// 수정 화면 이동 (postId)
    var onEditPost: ((String) -> Void)? = nil
    /// 연결된 액티비티 탭 (activityId)
    var onActivityTapped: ((String) -> Void)? = nil

    @State private var imageIndex: Int = 0
    @State private var showDeleteAlert = false
    @FocusState private var isInputFocused: Bool

    var body: some View {
        Group {
            if viewModel.isLoading {
                skeletonView
            } else if let post = viewModel.post {
                scrollContent(post: post)
            } else if viewModel.errorMessage != nil {
                errorView
            } else {
                skeletonView  // 초기 렌더 시 onAppear 전 잠깐 보이는 상태
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            commentInputBar
        }
        .background(Color.gray15)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { navigationToolbar }
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear {
            viewModel.onAppear()
        }
        .onChange(of: viewModel.isDeleted) { _, isDeleted in
            if isDeleted { onPop?() }
        }
        .alert("게시글을 삭제할까요?", isPresented: $showDeleteAlert) {
            Button("삭제", role: .destructive) { viewModel.deletePost() }
            Button("취소", role: .cancel) { }
        } message: {
            Text("삭제된 게시글은 복구할 수 없어요.")
        }
    }
}

// MARK: - Navigation Toolbar

private extension PostDetailView {

    @ToolbarContentBuilder
    var navigationToolbar: some ToolbarContent {

        // 타이틀
        ToolbarItem(placement: .principal) {
            Text("POST")
                .font(.paperlogy(.black, size: 18))
                .foregroundStyle(Color.deepSeafoam)
        }

        // 내 게시글 수정 / 삭제 메뉴 (onEditPost 콜백이 있을 때만 표시)
        if viewModel.isMyPost, let post = viewModel.post, onEditPost != nil {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        onEditPost?(post.id)
                    } label: {
                        Label("수정", systemImage: "pencil")
                    }
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("삭제", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.gray75)
                        .frame(width: 36, height: 36)
                        .contentShape(Rectangle())
                }
            }
        }
    }
}

// MARK: - Scroll Content

private extension PostDetailView {

    func scrollContent(post: PostDetail) -> some View {
        ScrollView {
            VStack(spacing: 0) {

                if !post.files.isEmpty {
                    imageCarousel(files: post.files)
                }

                infoSection(post: post)

                Divider()

                contentSection(post: post)

                if let activity = post.activity {
                    Divider()
                    linkedActivitySection(activity: activity)
                }

                Divider()

                likeRow(post: post)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(Color.gray0)

                commentsSection(comments: post.comments)
            }
        }
        .scrollIndicators(.hidden)
    }
}

// MARK: - Image Carousel

private extension PostDetailView {

    func imageCarousel(files: [String]) -> some View {
        ZStack(alignment: .bottom) {
            TabView(selection: $imageIndex) {
                ForEach(Array(files.enumerated()), id: \.offset) { index, url in
                    KFImage(URL(string: url))
                        .requestModifier(authImageModifier)
                        .placeholder { Color.lightSeafoam.opacity(0.5) }
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .clipped()
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 280)

            if files.count > 1 {
                HStack(spacing: 6) {
                    ForEach(0..<files.count, id: \.self) { i in
                        Circle()
                            .fill(i == imageIndex ? Color.gray0 : Color.gray0.opacity(0.45))
                            .frame(
                                width:  i == imageIndex ? 8 : 6,
                                height: i == imageIndex ? 8 : 6
                            )
                    }
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(.black.opacity(0.28), in: Capsule())
                .padding(.bottom, 14)
                .animation(.easeInOut(duration: 0.2), value: imageIndex)
            }
        }
    }
}

// MARK: - Info Section

private extension PostDetailView {

    func infoSection(post: PostDetail) -> some View {
        VStack(alignment: .leading, spacing: 12) {

            // 카테고리 + 국가
            HStack(spacing: 8) {
                Text(post.category)
                    .font(.pretendard(.medium, size: 12))
                    .foregroundStyle(Color.deepSeafoam)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.lightSeafoam.opacity(0.4), in: Capsule())
                    .overlay(Capsule().strokeBorder(Color.deepSeafoam.opacity(0.5), lineWidth: 1))

                Text(post.country)
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.gray60)

                Spacer()
            }

            // 제목
            Text(post.title)
                .font(.pretendard(.bold, size: 20))
                .foregroundStyle(Color.gray90)

            // 작성자 + 날짜
            HStack(spacing: 10) {
                KFImage(URL(string: post.creator.profileImage ?? ""))
                    .requestModifier(authImageModifier)
                    .placeholder { Circle().fill(Color.lightSeafoam) }
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 36, height: 36)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(post.creator.nick)
                        .font(.pretendard(.semiBold, size: 14))
                        .foregroundStyle(Color.gray90)
                    Text(formattedDate(post.createdAt))
                        .font(.pretendard(.regular, size: 12))
                        .foregroundStyle(Color.gray45)
                }

                Spacer()
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(Color.gray0)
    }
}

// MARK: - Content Section

private extension PostDetailView {

    func contentSection(post: PostDetail) -> some View {
        Text(post.content)
            .font(.pretendard(.regular, size: 15))
            .foregroundStyle(Color.gray75)
            .lineSpacing(5)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 20)
            .background(Color.gray0)
    }
}

// MARK: - Linked Activity Section

private extension PostDetailView {

    func linkedActivitySection(activity: PostActivitySummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {

            Text("연결된 액티비티")
                .font(.pretendard(.bold, size: 14))
                .foregroundStyle(Color.gray90)

            Button { onActivityTapped?(activity.id) } label: {
                HStack(spacing: 12) {

                    if let thumbnailUrl = activity.thumbnails.first {
                        KFImage(URL(string: thumbnailUrl))
                            .requestModifier(authImageModifier)
                            .placeholder { Color.lightSeafoam.opacity(0.4) }
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 64, height: 64)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                    } else {
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.lightSeafoam.opacity(0.4))
                            .frame(width: 64, height: 64)
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        if let category = activity.category {
                            Text(category)
                                .font(.pretendard(.medium, size: 11))
                                .foregroundStyle(Color.deepSeafoam)
                        }
                        if let title = activity.title {
                            Text(title)
                                .font(.pretendard(.semiBold, size: 14))
                                .foregroundStyle(Color.gray90)
                                .lineLimit(1)
                        }
                        if let country = activity.country {
                            Text(country)
                                .font(.pretendard(.regular, size: 12))
                                .foregroundStyle(Color.gray60)
                        }
                    }

                    Spacer()

                    Image(systemName: "chevron.right")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.gray45)
                }
                .padding(14)
                .background(Color.gray15, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Color.lightSeafoam, lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 20)
        .background(Color.gray0)
    }
}

// MARK: - Like Row

private extension PostDetailView {

    func likeRow(post: PostDetail) -> some View {
        HStack(spacing: 8) {
            Button {
                viewModel.toggleLike()
            } label: {
                HStack(spacing: 8) {
                    Image(post.isLike ? .likeFill : .likeEmpty)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 20, height: 20)
                        .foregroundStyle(post.isLike ? Color.rosyPunch : Color.gray60)

                    Text("\(post.likeCount)")
                        .font(.pretendard(.medium, size: 14))
                        .foregroundStyle(Color.gray60)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "bubble.left")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.gray60)
                Text("\(post.comments.count)")
                    .font(.pretendard(.medium, size: 14))
                    .foregroundStyle(Color.gray60)
            }
        }
    }
}

// MARK: - Comments Section

private extension PostDetailView {

    func commentsSection(comments: [PostComment]) -> some View {
        VStack(alignment: .leading, spacing: 0) {

            // 헤더
            HStack(spacing: 6) {
                Text("댓글")
                    .font(.pretendard(.bold, size: 15))
                    .foregroundStyle(Color.gray90)
                Text("\(comments.count)")
                    .font(.pretendard(.medium, size: 14))
                    .foregroundStyle(Color.deepSeafoam)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 16)
            .background(Color.gray0)

            // 목록
            if comments.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "bubble.left")
                        .font(.system(size: 36))
                        .foregroundStyle(Color.lightSeafoam)
                    Text("첫 댓글을 남겨보세요")
                        .font(.pretendard(.medium, size: 14))
                        .foregroundStyle(Color.gray60)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .background(Color.gray0)
            } else {
                VStack(spacing: 0) {
                    ForEach(comments) { comment in
                        commentRow(comment: comment)
                        Divider()
                            .padding(.leading, 20)
                    }
                }
                .background(Color.gray0)
            }
        }
        .padding(.bottom, 32)
    }

    func commentRow(comment: PostComment) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 10) {
                KFImage(URL(string: comment.creator.profileImage ?? ""))
                    .requestModifier(authImageModifier)
                    .placeholder { Circle().fill(Color.lightSeafoam) }
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(comment.creator.nick)
                            .font(.pretendard(.semiBold, size: 13))
                            .foregroundStyle(Color.gray90)
                        Text(relativeTime(from: comment.createdAt))
                            .font(.pretendard(.regular, size: 11))
                            .foregroundStyle(Color.gray45)
                    }
                    Text(comment.content)
                        .font(.pretendard(.regular, size: 14))
                        .foregroundStyle(Color.gray75)
                }

                Spacer()

                // 내 댓글에만 수정/삭제 메뉴 표시
                if viewModel.isMyComment(creatorId: comment.creator.id) {
                    commentMenuButton(
                        onEdit: {
                            viewModel.startEdit(commentId: comment.id, currentContent: comment.content)
                            isInputFocused = true
                        },
                        onDelete: { viewModel.deleteComment(commentId: comment.id) }
                    )
                }
            }

            // 답글 버튼
            Button {
                viewModel.startReply(to: comment)
                isInputFocused = true
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.turn.down.right")
                        .font(.system(size: 11))
                    Text("답글")
                        .font(.pretendard(.medium, size: 12))
                }
                .foregroundStyle(Color.gray45)
            }
            .padding(.leading, 42)

            if !comment.replies.isEmpty {
                VStack(spacing: 8) {
                    ForEach(comment.replies) { reply in
                        replyRow(reply: reply)
                    }
                }
                .padding(.leading, 42)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
    }

    func replyRow(reply: CommentReply) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "arrow.turn.down.right")
                .font(.system(size: 12))
                .foregroundStyle(Color.gray45)
                .padding(.top, 2)

            KFImage(URL(string: reply.creator.profileImage ?? ""))
                .requestModifier(authImageModifier)
                .placeholder { Circle().fill(Color.lightSeafoam) }
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 28, height: 28)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(reply.creator.nick)
                        .font(.pretendard(.semiBold, size: 12))
                        .foregroundStyle(Color.gray90)
                    Text(relativeTime(from: reply.createdAt))
                        .font(.pretendard(.regular, size: 11))
                        .foregroundStyle(Color.gray45)
                }
                Text(reply.content)
                    .font(.pretendard(.regular, size: 13))
                    .foregroundStyle(Color.gray75)
            }

            Spacer()

            // 내 대댓글에만 수정/삭제 메뉴 표시
            if viewModel.isMyComment(creatorId: reply.creator.id) {
                commentMenuButton(
                    onEdit: {
                        viewModel.startEdit(commentId: reply.id, currentContent: reply.content)
                        isInputFocused = true
                    },
                    onDelete: { viewModel.deleteComment(commentId: reply.id) }
                )
            }
        }
    }

    /// 수정 / 삭제 메뉴 버튼 (내 댓글·대댓글 공용)
    func commentMenuButton(onEdit: @escaping () -> Void, onDelete: @escaping () -> Void) -> some View {
        Menu {
            Button {
                onEdit()
            } label: {
                Label("수정", systemImage: "pencil")
            }
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("삭제", systemImage: "trash")
            }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 14))
                .foregroundStyle(Color.gray45)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
    }
}

// MARK: - Comment Input Bar

private extension PostDetailView {

    var commentInputBar: some View {
        VStack(spacing: 0) {
            // 답글/수정 컨텍스트 배너
            if viewModel.isReplying || viewModel.isEditing {
                inputContextBanner
            }

            Divider()

            HStack(alignment: .bottom, spacing: 12) {
                TextField(
                    "",
                    text: Binding(
                        get: { viewModel.commentText },
                        set: { viewModel.commentText = $0 }
                    ),
                    prompt: Text("댓글을 입력하세요.")
                        .foregroundColor(Color.gray45)
                        .font(.pretendard(.regular, size: 14)),
                    axis: .vertical
                )
                .focused($isInputFocused)
                .font(.pretendard(.regular, size: 14))
                .foregroundStyle(Color.gray90)
                .lineLimit(1...4)

                // 전송 버튼
                Button {
                    viewModel.submitComment()
                } label: {
                    if viewModel.isSubmitting {
                        ProgressView()
                            .frame(width: 30, height: 30)
                    } else {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 30))
                            .foregroundStyle(
                                viewModel.canSubmit ? Color.deepSeafoam : Color.gray30
                            )
                    }
                }
                .disabled(!viewModel.canSubmit)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color.gray0)
        }
    }

    var inputContextBanner: some View {
        HStack(spacing: 6) {
            if viewModel.isEditing {
                Image(systemName: "pencil")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.deepSeafoam)
                Text("댓글 수정 중")
                    .font(.pretendard(.medium, size: 12))
                    .foregroundStyle(Color.deepSeafoam)
            } else if let reply = viewModel.replyingTo {
                Image(systemName: "arrow.turn.down.right")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.deepSeafoam)
                Text("@\(reply.creator.nick)에게 답글")
                    .font(.pretendard(.medium, size: 12))
                    .foregroundStyle(Color.deepSeafoam)
            }

            Spacer()

            Button {
                viewModel.cancelInput()
                isInputFocused = false
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.gray45)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color.lightSeafoam.opacity(0.25))
    }
}

// MARK: - Error View

private extension PostDetailView {

    var errorView: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 44))
                .foregroundStyle(Color.lightSeafoam)
            Text("게시글을 불러올 수 없어요")
                .font(.pretendard(.semiBold, size: 16))
                .foregroundStyle(Color.gray60)
            Text(viewModel.errorMessage ?? "")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray45)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
            Button {
                viewModel.onAppear()
            } label: {
                Text("다시 시도")
                    .font(.pretendard(.semiBold, size: 14))
                    .foregroundStyle(Color.gray0)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(Color.deepSeafoam, in: Capsule())
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.top, 80)
    }
}

// MARK: - Skeleton

private extension PostDetailView {

    var skeletonView: some View {
        VStack(spacing: 0) {
            Color.lightSeafoam.opacity(0.4)
                .frame(height: 280)

            VStack(alignment: .leading, spacing: 14) {
                ForEach(0..<4, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.lightSeafoam.opacity(0.4))
                        .frame(maxWidth: .infinity)
                        .frame(height: 16)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .background(Color.gray0)
        }
    }
}

// MARK: - Helpers

private extension PostDetailView {

    func relativeTime(from dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: dateString) else { return dateString }
        let interval = Date().timeIntervalSince(date)
        if interval < 60    { return "방금 전" }
        if interval < 3600  { return "\(Int(interval / 60))분 전" }
        if interval < 86400 {
            let h = Int(interval / 3600)
            let m = Int(interval.truncatingRemainder(dividingBy: 3600) / 60)
            return m > 0 ? "\(h)시간 \(m)분 전" : "\(h)시간 전"
        }
        return "\(Int(interval / 86400))일 전"
    }

    func formattedDate(_ dateString: String) -> String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = iso.date(from: dateString) else { return dateString }
        let display = DateFormatter()
        display.locale = Locale(identifier: "ko_KR")
        display.dateFormat = "yyyy년 M월 d일"
        return display.string(from: date)
    }
}
