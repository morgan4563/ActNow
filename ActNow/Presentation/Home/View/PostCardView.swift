//
//  PostCardView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI
import Kingfisher

struct PostCardView: View {

    let post: PostSummary
    var onLikeTapped: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            creatorRow
            if !post.files.isEmpty {
                imageGrid
            }
            titleAndContent
            if let tags = post.activity?.tags, !tags.isEmpty {
                tagsRow(tags)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)

        Divider()
            .padding(.horizontal, 20)
    }
}

// MARK: - Creator Row

private extension PostCardView {

    var creatorRow: some View {
        HStack(spacing: 10) {
            KFImage(URL(string: post.creator.profileImage ?? ""))
                .requestModifier(authImageModifier)
                .placeholder { Circle().fill(Color.lightSeafoam) }
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 36, height: 36)
                .clipShape(Circle())

            Text(post.creator.nick)
                .font(.pretendard(.medium, size: 14))

            Spacer()

            Text(relativeTime(from: post.createdAt))
                .font(.pretendard(.regular, size: 12))
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - Image Grid

private extension PostCardView {

    private var gridHeight: CGFloat { 200 }

    var imageGrid: some View {
        Group {
            if post.files.count == 1 {
                singleImage(post.files[0])
            } else if post.files.count == 2 {
                doubleImage
            } else {
                tripleImage
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func singleImage(_ url: String) -> some View {
        imageCell(url: url, showPlay: true)
            .frame(maxWidth: .infinity)
            .frame(height: gridHeight)
            .overlay(alignment: .topLeading) { heartButton }
    }

    var doubleImage: some View {
        HStack(spacing: 2) {
            imageCell(url: post.files[0], showPlay: true)
                .frame(maxWidth: .infinity, maxHeight: gridHeight)
                .overlay(alignment: .topLeading) { heartButton }
            imageCell(url: post.files[1], showPlay: false)
                .frame(maxWidth: .infinity, maxHeight: gridHeight)
        }
    }

    var tripleImage: some View {
        HStack(spacing: 2) {
            imageCell(url: post.files[0], showPlay: true)
                .frame(maxWidth: .infinity, maxHeight: gridHeight)
                .overlay(alignment: .topLeading) { heartButton }

            VStack(spacing: 2) {
                imageCell(url: post.files[1], showPlay: false)
                    .frame(maxWidth: .infinity, maxHeight: (gridHeight - 2) / 2)
                imageCell(url: post.files[2], showPlay: false)
                    .frame(maxWidth: .infinity, maxHeight: (gridHeight - 2) / 2)
            }
            .frame(maxWidth: .infinity)
        }
    }

    func imageCell(url: String, showPlay: Bool) -> some View {
        KFImage(URL(string: url))
            .requestModifier(authImageModifier)
            .placeholder { Color.lightSeafoam.opacity(0.5) }
            .resizable()
            .aspectRatio(contentMode: .fill)
            .clipped()
            .overlay {
                if showPlay {
                    Image(systemName: "play.circle.fill")
                        .font(.system(size: 36))
                        .foregroundStyle(.white.opacity(0.85))
                }
            }
    }

    var heartButton: some View {
        Button {
            onLikeTapped?()
        } label: {
            Image(post.isLike ? .likeFill : .likeEmpty)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(post.isLike ? Color.rosyPunch : .white)
                .padding(10)
        }
    }
}

// MARK: - Title & Content

private extension PostCardView {

    var titleAndContent: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(post.title)
                .font(.pretendard(.semiBold, size: 15))
                .lineLimit(1)

            Text(post.content)
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
    }
}

// MARK: - Tags

private extension PostCardView {

    func tagsRow(_ tags: [String]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tags, id: \.self) { tag in
                    tagChip(tag)
                }
            }
        }
    }

    func tagChip(_ tag: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "location.fill")
                .font(.system(size: 9))
                .foregroundStyle(Color.blackSeafoam)
            Text(tag)
                .font(.pretendard(.regular, size: 12))
                .foregroundStyle(Color.blackSeafoam)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.lightSeafoam.opacity(0.4))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.deepSeafoam.opacity(0.5), lineWidth: 1)
        }
    }
}

// MARK: - Relative Time

private extension PostCardView {

    func relativeTime(from dateString: String) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = formatter.date(from: dateString) else { return dateString }

        let interval = Date().timeIntervalSince(date)
        if interval < 60 { return "방금 전" }
        if interval < 3600 {
            return "\(Int(interval / 60))분 전"
        }
        if interval < 86400 {
            let hours   = Int(interval / 3600)
            let minutes = Int(interval.truncatingRemainder(dividingBy: 3600) / 60)
            return minutes > 0 ? "\(hours)시간 \(minutes)분 전" : "\(hours)시간 전"
        }
        return "\(Int(interval / 86400))일 전"
    }
}

// MARK: - Preview Mock

#if DEBUG
extension PostSummary {
    static let mock = PostSummary(
        id: "1",
        country: "대만",
        category: "체험",
        title: "타이페이 스노클링 여행",
        content: "끝없이 펼쳐진 바다를 바라보며, 모든 고민이 잠시 멀어지는 느낌이었다. 잔잔한 파도 소리에 마음까지 편안해졌던 시간.",
        activity: PostActivitySummary(
            id: "1",
            title: "스노클링",
            country: "대만 타이페이",
            category: "체험",
            thumbnails: [],
            geolocation: ActivityGeolocation(longitude: 121.5, latitude: 25.0),
            price: ActivityPrice(original: 100_000, final: 89_000),
            tags: ["대만 타이페이", "타이페이 스노클링 초보자 스쿨 2기"],
            pointReward: nil,
            isAdvertisement: false,
            isKeep: false,
            keepCount: 0
        ),
        geolocation: PostGeolocation(longitude: 121.5, latitude: 25.0),
        creator: UserSummary(id: "1", nick: "씩씩한 새싹이", profileImage: nil, introduction: nil),
        files: [],
        isLike: false,
        likeCount: 0,
        createdAt: "2026-03-12T10:30:00.000Z",
        updatedAt: "2026-03-12T10:30:00.000Z"
    )
}
#endif

#Preview {
    PostCardView(post: .mock)
}
