//
//  OrderConfirmView.swift
//  ActNow
//

import SwiftUI
import Kingfisher

struct OrderConfirmView: View {

    let viewModel: OrderViewModel
    var onGoHome: (() -> Void)? = nil


    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                activitySummarySection
                divider
                reservationInfoSection
                divider
                participantSection
                divider
                priceSection
            }
        }
        .background(Color.gray15)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { navigationTitle }
        .toolbarBackground(Color.gray0, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom, spacing: 0) { payButton }
        // iamport V1 — fullScreenCover 없이 기존 NavigationStack nav 재사용
        // 0×0 오버레이로 뷰 계층에 embed → navigationController 상속
        // → 결제 WebView push 1회만 발생 (이중 전환 없음)
        .overlay {
            if viewModel.showPaymentSheet, let payment = viewModel.iamportPayment {
                IamportPaymentView(
                    userCode: SecretKey.iamportUserCode,
                    payment:  payment,
                    onResult: { response in viewModel.handlePaymentResult(response) }
                )
                .frame(width: 0, height: 0)
            }
        }
        // 결제 결과 시트
        .fullScreenCover(isPresented: Binding(
            get: { viewModel.showResult },
            set: { _ in }
        )) {
            PaymentResultView(viewModel: viewModel, onGoHome: onGoHome)
        }
    }
}

// MARK: - Navigation

private extension OrderConfirmView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("예약 확인")
                .font(.pretendard(.bold, size: 16))
                .foregroundStyle(Color.gray90)
        }
    }
}

// MARK: - Sections

private extension OrderConfirmView {

    var divider: some View {
        Rectangle()
            .fill(Color.gray15)
            .frame(height: 8)
    }

    // MARK: 액티비티 요약

    var activitySummarySection: some View {
        HStack(spacing: 14) {
            KFImage(URL(string: viewModel.activity.thumbnails.first ?? ""))
                .requestModifier(authImageModifier)
                .placeholder { RoundedRectangle(cornerRadius: 10).fill(Color.lightSeafoam) }
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: 80, height: 80)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 6) {
                Text(viewModel.activity.country ?? "")
                    .font(.pretendard(.medium, size: 12))
                    .foregroundStyle(Color.deepSeafoam)
                Text(viewModel.activity.title ?? "")
                    .font(.pretendard(.semiBold, size: 15))
                    .foregroundStyle(Color.gray90)
                    .lineLimit(2)
                Text(viewModel.activity.category ?? "")
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.gray45)
            }
            Spacer()
        }
        .padding(20)
        .background(Color.gray0)
    }

    // MARK: 예약 정보

    var reservationInfoSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("예약 정보")
                .font(.pretendard(.bold, size: 15))
                .foregroundStyle(Color.gray90)

            infoRow(label: "날짜", value: viewModel.selectedDate)
            infoRow(label: "시간", value: viewModel.selectedTime)
        }
        .padding(20)
        .background(Color.gray0)
    }

    func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.pretendard(.medium, size: 14))
                .foregroundStyle(Color.gray60)
            Spacer()
            Text(value)
                .font(.pretendard(.semiBold, size: 14))
                .foregroundStyle(Color.gray90)
        }
    }

    // MARK: 인원 선택

    var participantSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("인원 선택")
                    .font(.pretendard(.bold, size: 15))
                    .foregroundStyle(Color.gray90)
                Spacer()
                Text("최대 \(viewModel.maxParticipants)명")
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.gray45)
            }

            HStack(spacing: 24) {
                Spacer()

                // 감소 버튼
                Button {
                    viewModel.decrementParticipant()
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(
                            viewModel.participantCount > 1 ? Color.deepSeafoam : Color.gray30
                        )
                }
                .disabled(viewModel.participantCount <= 1)

                Text("\(viewModel.participantCount)")
                    .font(.pretendard(.bold, size: 24))
                    .foregroundStyle(Color.gray90)
                    .frame(minWidth: 36)

                // 증가 버튼
                Button {
                    viewModel.incrementParticipant()
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(
                            viewModel.participantCount < viewModel.maxParticipants
                                ? Color.deepSeafoam : Color.gray30
                        )
                }
                .disabled(viewModel.participantCount >= viewModel.maxParticipants)

                Spacer()
            }
        }
        .padding(20)
        .background(Color.gray0)
    }

    // MARK: 결제 정보

    var priceSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("결제 정보")
                .font(.pretendard(.bold, size: 15))
                .foregroundStyle(Color.gray90)

            infoRow(
                label: "1인 금액",
                value: "\(Int(viewModel.activity.price.final).formattedPrice)원"
            )
            infoRow(
                label: "인원",
                value: "\(viewModel.participantCount)명"
            )

            Divider()

            HStack {
                Text("총 결제 금액")
                    .font(.pretendard(.bold, size: 15))
                    .foregroundStyle(Color.gray90)
                Spacer()
                Text("\(viewModel.totalPrice.formattedPrice)원")
                    .font(.pretendard(.bold, size: 18))
                    .foregroundStyle(Color.deepSeafoam)
            }
        }
        .padding(20)
        .background(Color.gray0)
    }

    // MARK: 결제 버튼

    var payButton: some View {
        VStack(spacing: 0) {
            Divider()
            Button {
                viewModel.startPayment()
            } label: {
                Group {
                    if viewModel.isCreatingOrder {
                        ProgressView()
                            .tint(Color.gray0)
                    } else {
                        Text("\(viewModel.totalPrice.formattedPrice)원 결제하기")
                            .font(.pretendard(.bold, size: 18))
                            .foregroundStyle(Color.gray0)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Color.deepSeafoam)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            .disabled(viewModel.isCreatingOrder || viewModel.isValidating)
            .background(Color.gray0)
        }
    }
}

