//
//  BannerCarouselView.swift
//  ActNow
//

import SwiftUI
import Kingfisher

struct BannerCarouselView: View {

    let banners: [Banner]
    var onBannerTapped: ((Banner) -> Void)? = nil

    @State private var currentIndex = 0

    private let bannerHeight: CGFloat = 100

    var body: some View {
        TabView(selection: $currentIndex) {
            ForEach(Array(banners.enumerated()), id: \.offset) { index, banner in
                Button {
                    onBannerTapped?(banner)
                } label: {
                    KFImage(URL(string: banner.imageUrl.absoluteImageURL))
                        .requestModifier(authImageModifier)
                        .placeholder {
                            Color.lightSeafoam
                                .frame(maxWidth: .infinity)
                                .frame(height: bannerHeight)
                        }
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(maxWidth: .infinity)
                        .frame(height: bannerHeight)
                        .clipped()
                }
                .buttonStyle(.plain)
                .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .frame(height: bannerHeight)
        .overlay(alignment: .bottomTrailing) { pageIndicator }
        .task { await autoScroll() }
    }
}

// MARK: - Subviews

private extension BannerCarouselView {

    var pageIndicator: some View {
        Text("\(currentIndex + 1) / \(banners.count)")
            .font(.pretendard(.medium, size: 12))
            .foregroundStyle(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(.black.opacity(0.35), in: Capsule())
            .padding(.trailing, 12)
            .padding(.bottom, 10)
    }
}

// MARK: - Auto Scroll

private extension BannerCarouselView {

    func autoScroll() async {
        guard banners.count > 1 else { return }
        while !Task.isCancelled {
            try? await Task.sleep(for: .seconds(5))
            guard !Task.isCancelled else { return }
            withAnimation(.easeInOut(duration: 0.4)) {
                currentIndex = (currentIndex + 1) % banners.count
            }
        }
    }
}

// MARK: - Skeleton

struct BannerCarouselSkeletonView: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 0)
            .fill(Color.lightSeafoam.opacity(0.5))
            .frame(maxWidth: .infinity)
            .frame(height: 100)
    }
}
