//
//  ProfileView.swift
//  ActNow
//

import SwiftUI
import Kingfisher
import PhotosUI

struct ProfileView: View {

    let viewModel: ProfileViewModel
    @Environment(ProfileCoordinator.self) private var coordinator
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                profileHeaderSection
                activitySection
                    .padding(.top, 12)
                    .padding(.bottom, 32)
            }
        }
        .scrollIndicators(.hidden)
        .background(Color.gray15)
        .toolbar { navigationItems }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .onAppear { viewModel.onAppear() }
    }
}

// MARK: - Navigation

private extension ProfileView {

    var navigationItems: some ToolbarContent {
        Group {
            ToolbarItem(placement: .principal) {
                Text("PROFILE")
                    .font(.paperlogy(.black, size: 18))
                    .foregroundStyle(Color.deepSeafoam)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    coordinator.pushSettings()
                } label: {
                    Image(.setting)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .foregroundStyle(Color.gray45)
                }
            }
        }
    }
}

// MARK: - Profile Header

private extension ProfileView {

    var profileHeaderSection: some View {
        VStack(spacing: 0) {
            // 프로필 이미지
            profileImageView
                .padding(.top, 24)
                .padding(.bottom, 16)

            // 정보 카드
            infoCard
                .padding(.horizontal, 20)
                .padding(.bottom, 16)
        }
    }

    // MARK: 프로필 이미지
    // 외부 원 160×160 / 이미지 136×136 / 카메라 원 36×36 (5시 방향 θ=150°)

    var profileImageView: some View {
        ZStack {
            // 외부 배경 원 (스트로크 LightSeafoam 1pt, 약한 shadow)
            Circle()
                .fill(Color.gray0)
                .frame(width: 160, height: 160)
                .overlay(Circle().strokeBorder(Color.lightSeafoam, lineWidth: 1))
                .shadow(color: Color.gray100.opacity(0.1), radius: 10, x: 0, y: 3)

            // 프로필 이미지 136×136
            Group {
                if let urlStr = viewModel.user?.profileImage,
                   let url = URL(string: urlStr) {
                    KFImage(url)
                        .requestModifier(authImageModifier)
                        .placeholder { Circle().fill(Color.lightSeafoam) }
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } else {
                    Circle()
                        .fill(Color.lightSeafoam)
                        .overlay {
                            Image(systemName: "person.fill")
                                .resizable()
                                .scaledToFit()
                                .padding(28)
                                .foregroundStyle(Color.gray0)
                        }
                }
            }
            .frame(width: 136, height: 136)
            .clipShape(Circle())
            .overlay {
                if viewModel.isImageUploading {
                    Circle().fill(Color.gray100.opacity(0.4))
                    ProgressView().tint(.white)
                }
            }

            // 카메라 버튼 — PhotosPicker
            PhotosPicker(
                selection: $selectedItem,
                matching: .images,
                photoLibrary: .shared()
            ) {
                Image(.camera)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 20, height: 20)
                    .foregroundStyle(Color.deepSeafoam)
                    .frame(width: 36, height: 36)
                    .background(Color.gray0, in: Circle())
                    .overlay(Circle().strokeBorder(Color.lightSeafoam, lineWidth: 1))
            }
            .offset(x: 48, y: 52)
            .disabled(viewModel.isImageUploading)
        }
        .frame(width: 160, height: 160)
        .onChange(of: selectedItem) { _, newItem in
            guard let newItem else { return }
            Task {
                if let data = try? await newItem.loadTransferable(type: Data.self),
                   let image = UIImage(data: data),
                   let jpegData = image.jpegData(compressionQuality: 0.8) {
                    viewModel.uploadImage(jpegData)
                }
                selectedItem = nil
            }
        }
    }

    // MARK: 정보 카드
    // 350w × 244h / cornerRadius 16 / stroke LightSeafoam 1pt

    var infoCard: some View {
        VStack(spacing: 0) {

            // 닉네임 (정중앙) — top 20pt
            HStack {
                Spacer()
                if viewModel.isEditingNick {
                    TextField("닉네임", text: Binding(
                        get: { viewModel.nickInput },
                        set: { viewModel.nickInput = $0 }
                    ))
                    .font(.pretendard(.bold, size: 20))
                    .foregroundStyle(Color.gray90)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gray15, in: RoundedRectangle(cornerRadius: 8))
                    .frame(maxWidth: 200)
                    .submitLabel(.done)
                    .onSubmit { viewModel.saveNick() }
                } else {
                    Text(viewModel.user?.nick ?? "")
                        .font(.pretendard(.bold, size: 20))
                        .foregroundStyle(Color.gray90)
                }
                Spacer()
            }
            .padding(.top, 20)

            // 수정 버튼 — 오른쪽 상단에 absolute 위치 (overlay로 처리)

            // 소개 — 닉네임 아래 20pt
            Text(viewModel.user?.introduction ?? "")
                .font(.pretendard(.regular, size: 12))
                .foregroundStyle(Color.gray60)
                .lineLimit(2)
                .multilineTextAlignment(.center)
                .padding(.top, 16)
                .padding(.horizontal, 16)

            // 카테고리 랭킹 배지 — 소개 바로 아래
            HStack(spacing: 8) {
                if viewModel.categoryRanks.isEmpty {
                    Text("아직 참가한 액티비티가 없어요")
                        .font(.pretendard(.semiBold, size: 12))
                        .foregroundStyle(Color.gray0)
                        .padding(.horizontal, 14)
                        .frame(height: 24)
                        .background(Color.deepSeafoam, in: Capsule())
                } else {
                    ForEach(viewModel.categoryRanks, id: \.rank) { item in
                        Text("\(item.rank)위 \(item.category)")
                            .font(.pretendard(.semiBold, size: 12))
                            .foregroundStyle(Color.gray0)
                            .padding(.horizontal, 14)
                            .frame(height: 24)
                            .background(Color.deepSeafoam, in: Capsule())
                    }
                }
            }
            .padding(.top, 16)

            // 통계 컨테이너 — 배지 아래 20pt
            HStack(spacing: 0) {
                statItem(
                    icon: Image(.won),
                    value: formattedAmount(viewModel.totalSpent),
                    label: "총 사용 금액"
                )
                Rectangle()
                    .fill(Color.gray30)
                    .frame(width: 1, height: 40)
                statItem(
                    icon: Image(.point),
                    value: formattedPoints(viewModel.totalPoints),
                    label: "누적 적립 포인트"
                )
            }
            .padding(20)
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.gray30, lineWidth: 1))
            .padding(.top, 20)
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(width: 350)
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Color.lightSeafoam, lineWidth: 1))
        .overlay(alignment: .topTrailing) {
            Button {
                if viewModel.isEditingNick {
                    viewModel.saveNick()
                } else {
                    viewModel.startEditingNick()
                }
            } label: {
                Group {
                    if viewModel.isNickSaving {
                        ProgressView()
                            .tint(Color.deepSeafoam)
                            .frame(width: 14, height: 14)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                    } else {
                        Text(viewModel.isEditingNick ? "완료" : "수정")
                            .font(.pretendard(.semiBold, size: 12))
                            .foregroundStyle(Color.deepSeafoam)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 6)
                    }
                }
                .overlay(Capsule().strokeBorder(Color.deepSeafoam, lineWidth: 1))
            }
            .disabled(viewModel.isNickSaving)
            .padding(.top, 8)
            .padding(.trailing, 8)
        }
    }

    func statItem(icon: Image, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            icon
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
                .foregroundStyle(Color.blackSeafoam)
            Text(value)
                .font(.pretendard(.bold, size: 13))
                .foregroundStyle(Color.gray75)
            Text(label)
                .font(.pretendard(.medium, size: 12))
                .foregroundStyle(Color.gray45)
        }
        .frame(maxWidth: .infinity)
    }

    func formattedAmount(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return (formatter.string(from: NSNumber(value: value)) ?? "\(value)") + "원"
    }

    func formattedPoints(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return (formatter.string(from: NSNumber(value: value)) ?? "\(value)") + "P"
    }
}

// MARK: - Activity Section

private extension ProfileView {

    var activitySection: some View {
        VStack(alignment: .leading, spacing: 14) {
            // 헤더
            HStack {
                Text("내 액티비티")
                    .font(.pretendard(.bold, size: 14))
                    .foregroundStyle(Color.gray45)
                Spacer()
                Button {
                    // TODO: - 정렬 옵션
                } label: {
                    HStack(spacing: 4) {
                        Text("최신순")
                            .font(.pretendard(.semiBold, size: 12))
                            .foregroundStyle(Color.blackSeafoam)
                        Image(.sort)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 16, height: 16)
                            .foregroundStyle(Color.blackSeafoam)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)

            // 검색바
            searchBar
                .padding(.horizontal, 20)
                .padding(.top, 8)

            // 주문 카드 목록
            if viewModel.isLoading {
                skeletonList
            } else if viewModel.filteredOrders.isEmpty {
                emptyView
            } else {
                orderList
            }
        }
        .padding(.bottom, 20)
        .frame(maxWidth: .infinity)
        .background(Color.gray0)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.lightSeafoam)
                .frame(height: 1)
        }
    }

    var searchBar: some View {
        HStack(spacing: 10) {
            Image(.search)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 20, height: 20)
                .foregroundStyle(Color.deepSeafoam)
            TextField("", text: Binding(
                get: { viewModel.searchText },
                set: { viewModel.searchText = $0 }
            ), prompt:
                Text("내 액티비티를 검색해보세요.")
                    .font(.pretendard(.medium, size: 14))
                    .foregroundColor(Color.gray60)
            )
            .font(.pretendard(.medium, size: 14))
            .foregroundStyle(Color.gray90)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .background(Color.gray0, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.deepSeafoam, lineWidth: 1))
    }

    var orderList: some View {
        VStack(spacing: 12) {
            ForEach(viewModel.filteredOrders) { order in
                let rating = order.review?.reviewId.flatMap { viewModel.reviewRatings[$0] }
                OrderCardView(order: order, reviewRating: rating)
            }
        }
        .padding(.horizontal, 20)
    }

    var skeletonList: some View {
        VStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.lightSeafoam.opacity(0.5))
                    .frame(maxWidth: .infinity)
                    .frame(height: 140)
            }
        }
        .padding(.horizontal, 20)
    }

    var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "ticket")
                .font(.system(size: 40))
                .foregroundStyle(Color.gray45)
            Text("아직 참가한 액티비티가 없어요.")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray60)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}
