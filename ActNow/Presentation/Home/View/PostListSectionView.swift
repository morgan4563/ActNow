//
//  PostListSectionView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

struct PostListSectionView: View {

    let posts:         [PostSummary]
    let sortType:      PostSortType
    let onSortToggle:  () -> Void
    let onTapPost:     (String) -> Void
    var onLikeTapped:  ((String) -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            sectionHeader
                .padding(.horizontal, 20)
                .padding(.top, 20)

            if posts.isEmpty {
                emptyView
            } else {
                ForEach(posts) { post in
                    PostCardView(
                        post: post,
                        onLikeTapped: { onLikeTapped?(post.id) }
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { onTapPost(post.id) }
                }
            }
        }
    }
}

// MARK: - Subviews

private extension PostListSectionView {

    var sectionHeader: some View {
        HStack {
            Text("액티비티 포스트")
                .font(.pretendard(.bold, size: 14))
                .foregroundStyle(Color.gray90)

            Spacer()

            Button(action: onSortToggle) {
                HStack(spacing: 4) {
                    Text(sortType.buttonTitle)
                        .font(.pretendard(.semiBold, size: 12))
                        .foregroundStyle(Color.deepSeafoam)
                    Image(systemName: "line.3.horizontal.decrease")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.deepSeafoam)
                }
            }
        }
    }

    var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 44))
                .foregroundStyle(Color.lightSeafoam)
            Text("주변 게시글이 없어요")
                .font(.pretendard(.semiBold, size: 15))
                .foregroundStyle(Color.gray60)
            Text("다른 국가나 카테고리를 선택해보세요")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray45)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
    }

    var skeletonView: some View {
        VStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { _ in
                skeletonCard
                Divider()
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
                .frame(height: 200)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(width: 180, height: 14)
            RoundedRectangle(cornerRadius: 4)
                .fill(Color.lightSeafoam.opacity(0.5))
                .frame(maxWidth: .infinity, maxHeight: 12)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
    }
}

#Preview {
    ScrollView {
        PostListSectionView(
            posts: [],
            sortType: .createdAt,
            onSortToggle: {},
            onTapPost: { _ in }
        )
    }
}
