//
//  ActivityDetailView.swift
//  ActNow
//
//  Created by hyunMac on 3/13/26.
//

import SwiftUI
import Kingfisher
import MapKit

struct ActivityDetailView: View {

    @Environment(\.dismiss) private var dismiss

    let viewModel: ActivityDetailViewModel
    @State private var currentPage: Int = 0
    @State private var showChatRoom: Bool = false
    @State private var chatRoomViewModel: ChatRoomViewModel?

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.gray15.ignoresSafeArea()
            if let activity = viewModel.activity {
                scrollContent(activity: activity)
                bottomBar(activity: activity)
            } else if viewModel.isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .ignoresSafeArea(edges: .top)
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            viewModel.onAppear()
        }
        .onChange(of: viewModel.chatDestination?.roomId) { _, newValue in
            if let dest = viewModel.chatDestination {
                chatRoomViewModel = ChatRoomViewModel(
                    roomId: dest.roomId,
                    opponentId: dest.opponentId,
                    opponentNick: dest.opponentNick,
                    opponentProfileImage: dest.opponentProfileImage
                )
                showChatRoom = true
            }
        }
        .onChange(of: showChatRoom) { _, newValue in
            if !newValue {
                viewModel.chatDestination = nil
                chatRoomViewModel = nil
            }
        }
        .navigationDestination(isPresented: $showChatRoom) {
            if let vm = chatRoomViewModel {
                ChatRoomView(viewModel: vm)
            }
        }
    }
}

// MARK: - Scroll Content

private extension ActivityDetailView {

    func scrollContent(activity: ActivityDetail) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                imageSection(activity: activity)

                VStack(alignment: .leading, spacing: 0) {
                    // 설명 — 이미지 그라디언트 바로 아래 자연스럽게 이어짐
                    if let desc = activity.description, !desc.isEmpty {
                        Text(desc)
                            .font(.pretendard(.regular, size: 14))
                            .foregroundStyle(Color.gray60)
                            .lineSpacing(5)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 4)
                    }

                    statsSection(activity: activity)

                    restrictionsSection(activity: activity)

                    priceSection(activity: activity)

                    curriculumSection(activity: activity)
                        .padding(.top, 16)

                    if !activity.reservationList.isEmpty {
                        bookingSection(activity: activity)
                    }
                }
                .padding(.bottom, 84)
            }
        }
    }

    var sectionDivider: some View {
        Divider()
            .padding(.vertical, 20)
            .padding(.horizontal, 20)
    }
}

// MARK: - Image Section

private extension ActivityDetailView {

    func imageSection(activity: ActivityDetail) -> some View {
        ZStack(alignment: .bottom) {
            // 1. 이미지 캐러셀
            TabView(selection: $currentPage) {
                if activity.thumbnails.isEmpty {
                    Color.lightSeafoam.tag(0)
                } else {
                    ForEach(activity.thumbnails.indices, id: \.self) { index in
                        KFImage(URL(string: activity.thumbnails[index]))
                            .requestModifier(authImageModifier)
                            .placeholder { Color.lightSeafoam }
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .clipped()
                            .tag(index)
                    }
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 508)

            // 2. 흰색 그라디언트 — 이미지 하단 페이드
            // allowsHitTesting(false): 터치를 아래 TabView로 통과시켜 스와이프 가능하게
            LinearGradient(
                colors: [.clear, Color.gray15],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 216)
            .allowsHitTesting(false)

            // 3. 타이틀 · 위치 · 포인트 · 별점 오버레이
            VStack(alignment: .leading, spacing: 8) {
                // 페이지 인디케이터 (중앙 정렬)
                HStack {
                    Spacer()
                    pageIndicator(count: max(activity.thumbnails.count, 1))
                    Spacer()
                }
                .allowsHitTesting(false)

                // 타이틀
                if let title = activity.title {
                    Text(title)
                        .font(.paperlogy(.black, size: 26))
                        .foregroundStyle(Color.gray90)
                        .allowsHitTesting(false)
                }

                // 위치(gray60) + 포인트(gray90) + 별점
                HStack(spacing: 12) {
                    if let country = activity.country {
                        Text(country)
                            .font(.pretendard(.bold, size: 16))
                            .foregroundStyle(Color.gray60)
                    }

                    if let point = activity.pointReward, point > 0 {
                        HStack(spacing: 4) {
                            Image(.point)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 16, height: 16)
                                .foregroundStyle(Color.blackSeafoam)
                            Text("\(Int(point))P")
                                .font(.pretendard(.bold, size: 16))
                                .foregroundStyle(Color.gray90)
                        }
                    }

                    if viewModel.totalReviewCount >= 0 {
                        NavigationLink(value: HomeDestination.reviewList(viewModel.activityIdForReview)) {
                            HStack(spacing: 4) {
                                Image(.starFill)
                                    .resizable()
                                    .renderingMode(.template)
                                    .scaledToFit()
                                    .frame(width: 20, height: 20)
                                    .foregroundStyle(Color.rosyPunch)
                                Text(String(format: "%.1f", viewModel.averageRating))
                                    .font(.pretendard(.bold, size: 16))
                                    .foregroundStyle(Color.gray90)
                                Text("(\(viewModel.totalReviewCount))")
                                    .font(.pretendard(.regular, size: 16))
                                    .foregroundStyle(Color.gray60)
                                Image(systemName: "chevron.right")
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(Color.gray60)
                            }
                        }
                    }

                    Spacer()
                }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .overlay(alignment: .topLeading) { backButton }
        .overlay(alignment: .topTrailing) { topTrailingButtons }
    }

    var backButton: some View {
        Button { dismiss() } label: {
            Image(.chevron)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 22, height: 22)
                .foregroundStyle(.white)
                .padding(10)
                .background(.black.opacity(0.35), in: Circle())
        }
        .padding(.top, 56)
        .padding(.leading, 20)
    }

    var topTrailingButtons: some View {
        VStack(spacing: 12) {
            Button { viewModel.toggleKeep() } label: {
                Image(viewModel.isKeep ? .likeFill : .likeEmpty)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 22)
                    .foregroundStyle(viewModel.isKeep ? Color.rosyPunch : .white)
                    .padding(10)
                    .background(.black.opacity(0.35), in: Circle())
            }

            Button {
                viewModel.openChat()
            } label: {
                Image(systemName: "bubble.left")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 42, height: 42)
                    .background(.black.opacity(0.35), in: Circle())
            }
        }
        .padding(.top, 56)
        .padding(.trailing, 20)
    }

    func pageIndicator(count: Int) -> some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Circle()
                    .fill(index == currentPage ? Color.gray0 : Color.gray0.opacity(0.45))
                    .frame(
                        width:  index == currentPage ? 8 : 6,
                        height: index == currentPage ? 8 : 6
                    )
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(.black.opacity(0.28), in: Capsule())
        .animation(.easeInOut(duration: 0.2), value: currentPage)
    }
}

// MARK: - Stats Section

private extension ActivityDetailView {

    func statsSection(activity: ActivityDetail) -> some View {
        HStack(spacing: 16) {
            statItem(
                icon: Image(.buy),
                label: "누적 구매",
                value: "\(activity.totalOrderCount)회"
            )
            statItem(
                icon: Image(.keepFill),
                label: "KEEP",
                value: "\(viewModel.keepCount)회"
            )
            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
    }

    func statItem(icon: Image, label: String, value: String) -> some View {
        HStack(spacing: 6) {
            icon
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 16, height: 16)
                .foregroundStyle(Color.gray45)
            Text(label)
                .font(.pretendard(.medium, size: 13))
                .foregroundStyle(Color.gray45)
            Text(value)
                .font(.pretendard(.medium, size: 13))
                .foregroundStyle(Color.gray45)
        }
    }
}

// MARK: - Restrictions Section

private extension ActivityDetailView {

    func restrictionsSection(activity: ActivityDetail) -> some View {
        HStack(spacing: 12) {
            restrictionItem(
                icon: Image(.age),
                label: "연령제한",
                value: "\(Int(activity.restrictions.minAge))세"
            )
            restrictionItem(
                icon: Image(.height),
                label: "신장제한",
                value: "\(Int(activity.restrictions.minHeight))cm"
            )
            restrictionItem(
                icon: Image(.people),
                label: "최대참가인원",
                value: "\(Int(activity.restrictions.maxParticipants))명"
            )
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(Color.gray0, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.gray45, lineWidth: 1))
        .padding(.horizontal, 20)
        .padding(.vertical, 24)
    }

    func restrictionItem(icon: Image, label: String, value: String) -> some View {
        HStack(spacing: 10) {
            // 아이콘만 gray15 컨테이너로 감쌈
            icon
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(Color.gray60)
                .padding(4)
                .background(Color.gray15, in: RoundedRectangle(cornerRadius: 10))
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.pretendard(.medium, size: 10))
                    .foregroundStyle(Color.gray60)
                Text(value)
                    .font(.pretendard(.bold, size: 13))
                    .foregroundStyle(Color.gray75)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

// MARK: - Price Section

private extension ActivityDetailView {

    func priceSection(activity: ActivityDetail) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            let rate = discountRate(
                original: activity.price.original,
                final: activity.price.final
            )

            // 정가 (취소선)
            if rate > 0 {
                Text(formattedPrice(activity.price.original))
                    .font(.paperlogy(.black, size: 14))
                    .foregroundStyle(Color.gray45)
                    .strikethrough(true, color: Color.gray45)
            }

            // 판매가 + 최종 가격 + 할인율
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                if rate > 0 {
                    Text("판매가")
                        .font(.paperlogy(.black, size: 22))
                        .foregroundStyle(Color.gray45)
                }
                Text(formattedPrice(activity.price.final))
                    .font(.paperlogy(.black, size: 22))
                    .foregroundStyle(Color.gray75)

                if rate > 0 {
                    Text("\(rate)%")
                        .font(.paperlogy(.black, size: 22))
                        .foregroundStyle(Color.blackSeafoam)
                }
            }
        }
        .padding(.horizontal, 20)
    }
}

// MARK: - Curriculum Section

private extension ActivityDetailView {

    func curriculumSection(activity: ActivityDetail) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("액티비티 커리큘럼")
                .font(.pretendard(.bold, size: 14))
                .foregroundStyle(Color.gray45)
                .padding(.horizontal, 20)
                .padding(.top, 14)

            // 카드 컨테이너
            VStack(alignment: .leading, spacing: 0) {

                // ── 타임라인 ──────────────────────────────────────────────
                if !activity.schedule.isEmpty {
                    ForEach(activity.schedule.indices, id: \.self) { index in
                        curriculumItem(
                            item: activity.schedule[index],
                            isFirst: index == 0,
                            isLast: index == activity.schedule.count - 1
                        )
                    }
                }

                // ── 지도 ──────────────────────────────────────────────────
                let coord = CLLocationCoordinate2D(
                    latitude:  activity.geolocation.latitude,
                    longitude: activity.geolocation.longitude
                )

                Map(
                    initialPosition: .region(MKCoordinateRegion(
                        center: coord,
                        span: MKCoordinateSpan(latitudeDelta: 0.005, longitudeDelta: 0.005)
                    )),
                    interactionModes: []
                ) {
                    Marker("", image: ActNowImage.age.rawValue, coordinate: coord)
                        .tint(Color.blackSeafoam)
                }
                .mapStyle(.standard)
                .frame(height: 148)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.top, 16)

                // ── 주소 ──────────────────────────────────────────────────
                HStack(spacing: 8) {
                    Image(systemName: "location.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.deepSeafoam)

                    VStack(alignment: .leading, spacing: 2) {
                        if let country = activity.country {
                            Text(country)
                                .font(.pretendard(.semiBold, size: 14))
                                .foregroundStyle(Color.gray75)
                        }
                        if let address = viewModel.resolvedAddress {
                            Text(address)
                                .font(.pretendard(.regular, size: 12))
                                .foregroundStyle(Color.gray45)
                        }
                    }
                }
                .padding(.top, 10)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background(Color.gray0, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.gray45, lineWidth: 1))
            .padding(.horizontal, 20)
        }
    }

    func curriculumItem(item: ActivityScheduleItem, isFirst: Bool, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: 16) {

            // ── 타임라인 컬럼 ──────────────────────────────────────────────
            VStack(spacing: 0) {

                if isFirst {
                    // 첫 번째 아이템: duration 있으면 19pt 스페이서 전체 사용
                    if item.duration != nil {
                        Color.clear.frame(width: 8, height: 19)
                    }
                } else {
                    // 두 번째~ 아이템: 스페이서 영역에 상단 선 토막 배치
                    if item.duration != nil {
                        // 19pt 스페이서를 ① 상단 선(15pt) + ② 4pt gap 으로 분할
                        Rectangle()
                            .fill(Color.lightSeafoam)
                            .frame(width: 1.5, height: 15)
                        Color.clear.frame(width: 8, height: 4)
                    } else {
                        // duration 없으면 원이 최상단 → 4pt gap만
                        Color.clear.frame(width: 8, height: 4)
                    }
                }

                // 동그라미
                Circle()
                    .fill(Color.lightSeafoam)
                    .frame(width: 8, height: 8)

                // 하단 선 토막 — 4pt gap 후 HStack 바닥까지
                if !isLast {
                    Rectangle()
                        .fill(Color.lightSeafoam)
                        .frame(width: 2)
                        .padding(.top, 4)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: 8)

            // ── 텍스트 컬럼 ────────────────────────────────────────────────
            VStack(alignment: .leading, spacing: 4) {
                if let duration = item.duration {
                    Text(duration)
                        .font(.pretendard(.medium, size: 10))
                        .foregroundStyle(Color.gray45)
                }
                if let description = item.description {
                    Text(description)
                        .font(.pretendard(.bold, size: 13))
                        .foregroundStyle(Color.gray75)
                }
            }
            .padding(.bottom, isLast ? 0 : 12)
        }
    }
}

// MARK: - Booking Section

private extension ActivityDetailView {

    func bookingSection(activity: ActivityDetail) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("액티비티 예약설정")
                .font(.pretendard(.bold, size: 14))
                .foregroundStyle(Color.gray45)
                .padding(.horizontal, 20)
                .padding(.top, 24)

            // 날짜 칩
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(activity.reservationList, id: \.itemName) { item in
                        let isSelected = viewModel.selectedDate == item.itemName
                        Text(formattedDate(item.itemName))
                            .font(isSelected
                                  ? .pretendard(.bold, size: 13)
                                  : .pretendard(.medium, size: 13))
                            .foregroundStyle(isSelected ? Color.deepSeafoam : Color.gray75)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(
                                isSelected ? Color.lightSeafoam : Color.gray0,
                                in: Capsule()
                            )
                            .overlay(
                                Capsule()
                                    .stroke(
                                        isSelected ? Color.deepSeafoam : Color.gray30,
                                        lineWidth: 1
                                    )
                            )
                            .onTapGesture { viewModel.selectDate(item.itemName) }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 1)
            }

            // 시간 그리드 컨테이너
            if let reservationItem = viewModel.selectedReservationItem {
                timeGrid(times: reservationItem.times)
                    .padding(.top, 16)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 20)
                    .background(Color.gray0, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.gray30, lineWidth: 1)
                    )
                    .padding(.horizontal, 20)
            }
        }
        .padding(.bottom, 20)
    }

    func timeGrid(times: [ActivityReservationTime]) -> some View {
        let morningTimes   = times.filter { isMorning($0.time ?? "") }
        let afternoonTimes = times.filter { !isMorning($0.time ?? "") }

        return VStack(alignment: .leading, spacing: 16) {
            if !morningTimes.isEmpty {
                timePeriodGrid(label: "오전", times: morningTimes)
            }
            if !afternoonTimes.isEmpty {
                timePeriodGrid(label: "오후", times: afternoonTimes)
            }
        }
    }

    func timePeriodGrid(label: String, times: [ActivityReservationTime]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(label)
                .font(.pretendard(.medium, size: 13))
                .foregroundStyle(Color.gray45)

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 4),
                spacing: 10
            ) {
                ForEach(Array(times.enumerated()), id: \.offset) { _, slot in
                    let time       = slot.time ?? ""
                    let isReserved = slot.isReserved ?? false
                    let isSelected = viewModel.selectedTime == time

                    Text(displayTime(time))
                        .font(isSelected
                              ? .pretendard(.bold, size: 13)
                              : .pretendard(.medium, size: 13))
                        .foregroundStyle(
                            isSelected  ? Color.deepSeafoam :
                            isReserved  ? Color.gray45      : Color.gray75
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            isSelected  ? Color.lightSeafoam :
                            isReserved  ? Color.gray15       : Color.gray0,
                            in: Capsule()
                        )
                        .overlay(
                            Capsule()
                                .stroke(
                                    isSelected ? Color.deepSeafoam : Color.gray30,
                                    lineWidth: 1
                                )
                        )
                        .padding(.horizontal, 2)
                        .onTapGesture {
                            guard !isReserved else { return }
                            viewModel.selectTime(time)
                        }
                }
            }
        }
    }
}

// MARK: - Bottom Bar

private extension ActivityDetailView {

    func bottomBar(activity: ActivityDetail) -> some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(formattedPrice(activity.price.final))
                        .font(.pretendard(.bold, size: 20))
                        .foregroundStyle(Color.gray90)
                    if let date = viewModel.selectedDate,
                       let time = viewModel.selectedTime {
                        Text("\(formattedDateLong(date)) · \(displayTime(time))")
                            .font(.pretendard(.regular, size: 12))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                NavigationLink(
                    value: HomeDestination.orderConfirm(
                        activity.id,
                        viewModel.selectedDate ?? "",
                        viewModel.selectedTime ?? ""
                    )
                ) {
                    Text("결제하기")
                        .font(.pretendard(.bold, size: 20))
                        .foregroundStyle(Color.gray0)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 14)
                        .background(
                            viewModel.canReserve ? Color.blackSeafoam : Color.gray30,
                            in: RoundedRectangle(cornerRadius: 12)
                        )
                }
                .disabled(!viewModel.canReserve)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 6)
            .background(.white)
        }
    }
}

// MARK: - Helpers

private extension ActivityDetailView {

    /// "yyyy-MM-dd" → "yyyy년 M월 d일"
    func formattedDateLong(_ dateString: String) -> String {
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd"
        guard let date = input.date(from: dateString) else { return dateString }
        let output = DateFormatter()
        output.dateFormat = "yyyy년 M월 d일"
        return output.string(from: date)
    }

    /// "yyyy-MM-dd" → "M월 d일"
    func formattedDate(_ dateString: String) -> String {
        let input = DateFormatter()
        input.dateFormat = "yyyy-MM-dd"
        guard let date = input.date(from: dateString) else { return dateString }
        let output = DateFormatter()
        output.dateFormat = "M월 d일"
        return output.string(from: date)
    }

    func formattedPrice(_ price: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return (formatter.string(from: NSNumber(value: Int(price))) ?? "\(Int(price))") + "원"
    }

    func discountRate(original: Double, final: Double) -> Int {
        guard original > 0, final < original else { return 0 }
        return Int((1.0 - final / original) * 100)
    }

    func isMorning(_ time: String) -> Bool {
        guard let hour = Int(time.components(separatedBy: ":").first ?? "") else { return true }
        return hour < 12
    }

    func displayTime(_ time: String) -> String {
        let parts = time.components(separatedBy: ":")
        guard parts.count >= 2, let hour = Int(parts[0]) else { return time }
        let h = hour == 0 ? 12 : (hour >= 13 ? hour - 12 : hour)
        return "\(h):\(parts[1])"
    }
}
