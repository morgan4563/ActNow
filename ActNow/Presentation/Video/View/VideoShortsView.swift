//
//  VideoShortsView.swift
//  ActNow
//

import SwiftUI
import AVKit
import Kingfisher

struct VideoShortsView: View {

    let viewModel: VideoShortsViewModel
    let availableHeight: CGFloat

    private let headerHeight: CGFloat = 40
    private var itemHeight: CGFloat { availableHeight - headerHeight }

    var body: some View {
        VStack(spacing: 0) {
            customHeader

            if viewModel.isLoading && viewModel.videos.isEmpty {
                loadingView
            } else if viewModel.videos.isEmpty {
                emptyView
            } else {
                shortsPageView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
    }
}

// MARK: - Custom Header

private extension VideoShortsView {

    var customHeader: some View {
        Text("SHORTS")
            .font(.paperlogy(.black, size: 18))
            .foregroundStyle(Color.gray0)
            .frame(maxWidth: .infinity, alignment: .center)
            .frame(height: headerHeight)
            .background(Color.black)
    }
}

// MARK: - Shorts Pager

private extension VideoShortsView {

    var shortsPageView: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(spacing: 0) {
                ForEach(Array(viewModel.videos.enumerated()), id: \.element.id) { index, video in
                    VideoShortsItemView(
                        video: video,
                        streamUrl: viewModel.streamUrl(for: video.id),
                        isActive: viewModel.currentIndex == index,
                        onLikeTapped: { viewModel.toggleLike(videoId: video.id) }
                    )
                    .frame(height: itemHeight)
                    .id(index)
                    .onAppear { viewModel.loadMoreIfNeeded(currentVideo: video) }
                }

                if viewModel.isLastPage {
                    endOfVideosView
                        .frame(height: itemHeight)
                        .id("end")
                }
            }
            .scrollTargetLayout()
        }
        .scrollTargetBehavior(.viewAligned(limitBehavior: .always))
        .scrollPosition(id: Binding<Int?>(
            get: { viewModel.currentIndex },
            set: { if let id = $0 { viewModel.currentIndex = id } }
        ))
        .clipped()
    }
}

// MARK: - End of Videos

private extension VideoShortsView {

    var endOfVideosView: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(Color.gray45)

            Text("모든 영상을 다 봤어요")
                .font(.pretendard(.semiBold, size: 16))
                .foregroundStyle(Color.gray0)

            Text("새로운 영상을 기다려주세요")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray45)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black)
    }
}

// MARK: - Loading / Empty

private extension VideoShortsView {

    var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(Color.gray0)
                .scaleEffect(1.2)
            Text("영상을 불러오는 중...")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray45)
        }
    }

    var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "play.slash")
                .font(.system(size: 44))
                .foregroundStyle(Color.gray45)
            Text("아직 등록된 영상이 없어요.")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray60)
        }
    }
}

// MARK: - AVPlayer UIViewRepresentable (시스템 컨트롤 없이 재생)

struct PlayerView: UIViewRepresentable {
    let player: AVPlayer

    func makeUIView(context: Context) -> UIView {
        let view = PlayerUIView(player: player)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {}

    private class PlayerUIView: UIView {
        private let playerLayer = AVPlayerLayer()

        init(player: AVPlayer) {
            super.init(frame: .zero)
            playerLayer.player = player
            playerLayer.videoGravity = .resizeAspectFill
            layer.addSublayer(playerLayer)
        }

        required init?(coder: NSCoder) { fatalError() }

        override func layoutSubviews() {
            super.layoutSubviews()
            playerLayer.frame = bounds
        }
    }
}

// MARK: - Single Shorts Item

struct VideoShortsItemView: View {

    let video: Video
    let streamUrl: URL?
    let isActive: Bool
    let onLikeTapped: () -> Void

    @State private var player: AVPlayer?
    @State private var loopObserver: NSObjectProtocol?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                Color.black

                // 썸네일 (스트리밍 로드 전 배경)
                if player == nil,
                   let url = URL(string: video.thumbnailUrl.absoluteImageURL) {
                    KFImage(url)
                        .requestModifier(authImageModifier)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                }

                // HLS 영상 플레이어 (시스템 컨트롤 없음)
                if let player {
                    PlayerView(player: player)
                        .frame(width: geo.size.width, height: geo.size.height)
                }

                // 오버레이 (하단 정보 + 우측 버튼)
                videoOverlay
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .onChange(of: streamUrl) { _, newUrl in
            guard newUrl != nil else { return }
            setupPlayer(url: newUrl)
        }
        .onChange(of: isActive) { _, active in
            if active {
                if player == nil, let streamUrl {
                    setupPlayer(url: streamUrl)
                } else {
                    player?.seek(to: .zero)
                    player?.play()
                }
            } else {
                player?.pause()
            }
        }
        .onAppear {
            if let streamUrl, player == nil {
                setupPlayer(url: streamUrl)
            } else if isActive {
                player?.play()
            }
        }
        .onDisappear {
            cleanupPlayer()
        }
    }

    // MARK: - Player Lifecycle

    private func setupPlayer(url: URL?) {
        guard let url else { return }
        cleanupPlayer()

        let item = AVPlayerItem(url: url)
        let avPlayer = AVPlayer(playerItem: item)
        avPlayer.isMuted = false

        // 반복 재생
        loopObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: item,
            queue: .main
        ) { _ in
            avPlayer.seek(to: .zero)
            avPlayer.play()
        }

        player = avPlayer
        if isActive {
            avPlayer.play()
        }
    }

    private func cleanupPlayer() {
        player?.pause()
        if let observer = loopObserver {
            NotificationCenter.default.removeObserver(observer)
            loopObserver = nil
        }
        player = nil
    }
}

// MARK: - Overlay

private extension VideoShortsItemView {

    var videoOverlay: some View {
        ZStack(alignment: .bottom) {
            // 하단 그라데이션
            LinearGradient(
                colors: [.clear, .black.opacity(0.6)],
                startPoint: UnitPoint(x: 0.5, y: 0.55),
                endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: 0) {
                Spacer()

                // 우측 액션 버튼 (좋아요 + 조회수)
                HStack {
                    Spacer()
                    actionButtons
                }
                .padding(.trailing, 16)
                .padding(.bottom, 20)

                // 제목
                Text(video.title)
                    .font(.pretendard(.bold, size: 15))
                    .foregroundStyle(Color.gray0)
                    .lineLimit(2)
                    .padding(.horizontal, 16)

                // 설명
                if !video.description.isEmpty {
                    Text(video.description)
                        .font(.pretendard(.regular, size: 13))
                        .foregroundStyle(Color.gray0.opacity(0.7))
                        .lineLimit(1)
                        .padding(.horizontal, 16)
                        .padding(.top, 4)
                }

                Spacer().frame(height: 12)
            }
        }
    }

    var actionButtons: some View {
        VStack(spacing: 20) {
            // 좋아요
            Button {
                onLikeTapped()
            } label: {
                VStack(spacing: 4) {
                    Image(video.isLiked ? .likeFill : .likeEmpty)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 28, height: 28)
                        .foregroundStyle(video.isLiked ? Color.rosyPunch : Color.gray0)

                    Text(formattedCount(video.likeCount))
                        .font(.pretendard(.semiBold, size: 12))
                        .foregroundStyle(Color.gray0)
                }
            }
            .buttonStyle(.plain)

            // 조회수
            VStack(spacing: 4) {
                Image(systemName: "eye.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Color.gray0)

                Text(formattedCount(video.viewCount))
                    .font(.pretendard(.semiBold, size: 12))
                    .foregroundStyle(Color.gray0)
            }
        }
    }

    func formattedCount(_ count: Int) -> String {
        if count >= 10000 {
            return String(format: "%.1fK", Double(count) / 1000)
        } else if count >= 1000 {
            return String(format: "%.1fK", Double(count) / 1000)
        }
        return "\(count)"
    }
}
