//
//  PostListView.swift
//  ActNow
//

import SwiftUI

struct PostListView: View {

    let viewModel: PostListViewModel
    var onPostTapped: ((String) -> Void)? = nil   // postId
    var onWritePost: (() -> Void)? = nil

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            ScrollView {
                LazyVStack(spacing: 0) {
                    if viewModel.isLoading {
                        skeletonList
                    } else if viewModel.posts.isEmpty {
                        emptyView
                    } else {
                        ForEach(viewModel.posts) { post in
                            PostCardView(
                                post: post,
                                onLikeTapped: { viewModel.toggleLike(postId: post.id) },
                                backgroundColor: Color.gray15
                            )
                            .contentShape(Rectangle())
                            .onTapGesture { onPostTapped?(post.id) }
                            .onAppear { viewModel.loadMoreIfNeeded(currentId: post.id) }
                        }

                        if viewModel.isLoadingMore {
                            ProgressView()
                                .padding(.vertical, 20)
                        }
                    }
                }
                .padding(.bottom, 100)
            }
            .scrollIndicators(.hidden)
            .background(Color.gray15)
            .refreshable { viewModel.reload() }

            writeButton
                .padding(.trailing, 20)
                .padding(.bottom, 28)
        }
        .toolbar {
            navigationTitle
            sortToolbarItem
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
    }
}

// MARK: - Navigation

private extension PostListView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("POST")
                .font(.paperlogy(.black, size: 18))
                .foregroundStyle(Color.deepSeafoam)
        }
    }
}

// MARK: - Sort Toolbar

extension PostListView {

    var sortToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button { viewModel.toggleSort() } label: {
                HStack(spacing: 4) {
                    Text(viewModel.sortType.buttonTitle)
                        .font(.pretendard(.semiBold, size: 13))
                        .foregroundStyle(Color.deepSeafoam)
                    Image(systemName: "line.3.horizontal.decrease")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.deepSeafoam)
                }
            }
        }
    }
}

// MARK: - Subviews

private extension PostListView {

    var writeButton: some View {
        Button { onWritePost?() } label: {
            HStack(spacing: 6) {
                Image(systemName: "pencil")
                    .font(.system(size: 15, weight: .semibold))
                Text("글쓰기")
                    .font(.pretendard(.semiBold, size: 14))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                Capsule()
                    .fill(Color.deepSeafoam)
                    .shadow(color: .black.opacity(0.18), radius: 8, x: 0, y: 4)
            )
        }
    }

    var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 52))
                .foregroundStyle(Color.lightSeafoam)
            Text("아직 게시글이 없어요")
                .font(.pretendard(.semiBold, size: 16))
                .foregroundStyle(Color.gray60)
            Text("첫 번째 게시글을 작성해보세요!")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray45)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 120)
    }

    var skeletonList: some View {
        VStack(spacing: 0) {
            ForEach(0..<5, id: \.self) { _ in
                skeletonCard
                Divider().padding(.horizontal, 20)
            }
        }
    }

    var skeletonCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Circle()
                    .fill(Color.lightSeafoam.opacity(0.5))
                    .frame(width: 36, height: 36)
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.lightSeafoam.opacity(0.5))
                    .frame(width: 100, height: 14)
            }
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(maxWidth: .infinity)
                .frame(height: 180)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(width: 200, height: 14)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(maxWidth: .infinity, maxHeight: 12)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}
