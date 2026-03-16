//
//  SearchPostCardView.swift
//  ActNow
//
//  검색 결과 — 게시글 가로 카드

import SwiftUI
import Kingfisher

struct SearchPostCardView: View {

    let post: PostSummary

    var body: some View {
        HStack(spacing: 12) {
            // 텍스트 정보
            VStack(alignment: .leading, spacing: 6) {
                // 카테고리 + 국가
                HStack(spacing: 6) {
                    Text(post.category)
                        .font(.pretendard(.medium, size: 11))
                        .foregroundStyle(Color.deepSeafoam)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color.lightSeafoam.opacity(0.4), in: Capsule())
                    Text(post.country)
                        .font(.pretendard(.regular, size: 11))
                        .foregroundStyle(Color.gray60)
                }

                // 제목
                Text(post.title)
                    .font(.pretendard(.bold, size: 15))
                    .foregroundStyle(Color.gray90)
                    .lineLimit(1)

                // 본문 미리보기
                Text(post.content)
                    .font(.pretendard(.regular, size: 13))
                    .foregroundStyle(Color.gray60)
                    .lineLimit(2)

                // 작성자 + 좋아요
                HStack(spacing: 8) {
                    Text(post.creator.nick)
                        .font(.pretendard(.medium, size: 12))
                        .foregroundStyle(Color.gray45)
                    HStack(spacing: 3) {
                        Image(.likeEmpty)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 12, height: 12)
                            .foregroundStyle(Color.rosyPunch)
                        Text("\(post.likeCount)")
                            .font(.pretendard(.medium, size: 12))
                            .foregroundStyle(Color.gray60)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            // 대표 이미지 (있을 때만)
            if let imageUrl = post.files.first {
                KFImage(URL(string: imageUrl))
                    .requestModifier(authImageModifier)
                    .placeholder { Color.lightSeafoam }
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
        .padding(14)
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
