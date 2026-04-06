//
//  ReviewListView.swift
//  ActNow
//

import SwiftUI
import Kingfisher

struct ReviewListView: View {

    @Environment(\.dismiss) private var dismiss

    let viewModel: ReviewListViewModel

    var body: some View {
        VStack(spacing: 0) {
            customHeader

            if viewModel.isLoading && viewModel.reviews.isEmpty {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if viewModel.reviews.isEmpty {
                emptyView
            } else {
                reviewList
            }
        }
        .background(Color.gray15)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
    }
}

// MARK: - Header

private extension ReviewListView {

    var customHeader: some View {
        ZStack {
            Text("리뷰")
                .font(.pretendard(.bold, size: 17))
                .foregroundStyle(Color.gray90)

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
            .padding(.horizontal, 20)
        }
        .frame(height: 44)
        .background(Color.gray0)
    }
}

// MARK: - Rating Summary

private extension ReviewListView {

    var ratingSummaryCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                // 평균 별점 (큰 텍스트)
                Text(String(format: "%.1f", viewModel.averageRating))
                    .font(.paperlogy(.black, size: 36))
                    .foregroundStyle(Color.gray90)

                VStack(alignment: .leading, spacing: 4) {
                    // 별 아이콘
                    HStack(spacing: 2) {
                        ForEach(1...5, id: \.self) { star in
                            Image(systemName: starIcon(for: star, rating: viewModel.averageRating))
                                .font(.system(size: 14))
                                .foregroundStyle(Color.orange)
                        }
                    }
                    Text("\(viewModel.totalReviewCount)개의 리뷰")
                        .font(.pretendard(.medium, size: 13))
                        .foregroundStyle(Color.gray45)
                }

                Spacer()
            }

            // 별점 분포 바
            VStack(spacing: 6) {
                ForEach((1...5).reversed(), id: \.self) { star in
                    ratingBar(star: star)
                }
            }
        }
        .padding(20)
        .background(Color.gray0, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    func ratingBar(star: Int) -> some View {
        let count = viewModel.ratings.first(where: { $0.rating == star })?.count ?? 0
        let maxCount = viewModel.ratings.map(\.count).max() ?? 1
        let ratio = maxCount > 0 ? CGFloat(count) / CGFloat(maxCount) : 0

        return HStack(spacing: 8) {
            Text("\(star)")
                .font(.pretendard(.medium, size: 12))
                .foregroundStyle(Color.gray45)
                .frame(width: 12)

            Image(systemName: "star.fill")
                .font(.system(size: 10))
                .foregroundStyle(Color.orange)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gray15)
                        .frame(height: 6)
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.orange)
                        .frame(width: geo.size.width * ratio, height: 6)
                }
            }
            .frame(height: 6)

            Text("\(count)")
                .font(.pretendard(.medium, size: 12))
                .foregroundStyle(Color.gray45)
                .frame(width: 28, alignment: .trailing)
        }
    }

    func starIcon(for position: Int, rating: Double) -> String {
        if rating >= Double(position) {
            return "star.fill"
        } else if rating >= Double(position) - 0.5 {
            return "star.leadinghalf.filled"
        }
        return "star"
    }
}

// MARK: - Review List

private extension ReviewListView {

    var reviewList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ratingSummaryCard

                ForEach(viewModel.reviews) { review in
                    reviewCard(review: review)
                        .onAppear { viewModel.loadMoreIfNeeded(currentReview: review) }
                }

                if viewModel.isLoading {
                    ProgressView()
                        .padding(.vertical, 20)
                }
            }
            .padding(.bottom, 20)
        }
    }

    func reviewCard(review: ReviewSummary) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // 프로필 + 이름 + 별점
            HStack(spacing: 10) {
                if let profileUrl = review.creator.profileImage,
                   let url = URL(string: profileUrl.absoluteImageURL) {
                    KFImage(url)
                        .requestModifier(authImageModifier)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 36, height: 36)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray30)
                        .frame(width: 36, height: 36)
                        .overlay {
                            Image(systemName: "person.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(Color.gray45)
                        }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(review.creator.nick)
                        .font(.pretendard(.semiBold, size: 14))
                        .foregroundStyle(Color.gray75)

                    HStack(spacing: 4) {
                        HStack(spacing: 1) {
                            ForEach(1...5, id: \.self) { star in
                                Image(systemName: star <= review.rating ? "star.fill" : "star")
                                    .font(.system(size: 10))
                                    .foregroundStyle(Color.orange)
                            }
                        }
                        Text(formattedDate(review.createdAt))
                            .font(.pretendard(.regular, size: 11))
                            .foregroundStyle(Color.gray45)
                    }
                }

                Spacer()
            }

            // 리뷰 내용
            Text(review.content)
                .font(.pretendard(.regular, size: 14))
                .foregroundStyle(Color.gray75)
                .lineSpacing(4)

            // 리뷰 이미지
            if !review.reviewImageUrls.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(review.reviewImageUrls, id: \.self) { imageUrl in
                            if let url = URL(string: imageUrl) {
                                KFImage(url)
                                    .requestModifier(authImageModifier)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 100, height: 100)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                        }
                    }
                }
            }

            // 예약 정보
            HStack(spacing: 6) {
                Image(systemName: "calendar")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.gray45)
                Text("\(formattedReservationDate(review.reservationItemName)) · \(review.reservationItemTime)")
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.gray45)
            }
        }
        .padding(20)
        .background(Color.gray0, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }
}

// MARK: - Empty

private extension ReviewListView {

    var emptyView: some View {
        VStack(spacing: 16) {
            Image(systemName: "star.slash")
                .font(.system(size: 44))
                .foregroundStyle(Color.gray45)
            Text("아직 작성된 리뷰가 없어요.")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray60)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Helpers

private extension ReviewListView {

    /// ISO8601 → "yyyy.MM.dd"
    func formattedDate(_ isoString: String) -> String {
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        guard let date = iso.date(from: isoString) else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: date)
    }

    /// "yyyy-MM-dd" → "M월 d일"
    func formattedReservationDate(_ dateString: String) -> String {
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd"
        guard let date = input.date(from: dateString) else { return dateString }
        let output = DateFormatter()
        output.dateFormat = "M월 d일"
        return output.string(from: date)
    }
}
