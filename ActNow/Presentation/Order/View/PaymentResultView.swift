//
//  PaymentResultView.swift
//  ActNow
//

import SwiftUI

struct PaymentResultView: View {

    let viewModel: OrderViewModel

    @Environment(HomeCoordinator.self) private var coordinator

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            resultIcon
            Spacer().frame(height: 24)
            resultTitle
            Spacer().frame(height: 40)
            if viewModel.isSuccess, let order = viewModel.orderResult {
                orderSummary(order: order)
            } else {
                errorMessage
            }
            Spacer()
            homeButton
        }
        .padding(.horizontal, 24)
        .background(Color.gray15.ignoresSafeArea())
    }
}

// MARK: - Components

private extension PaymentResultView {

    var resultIcon: some View {
        Image(systemName: viewModel.isSuccess ? "checkmark.circle.fill" : "xmark.circle.fill")
            .font(.system(size: 72))
            .foregroundStyle(viewModel.isSuccess ? Color.deepSeafoam : Color.rosyPunch)
    }

    var resultTitle: some View {
        Text(viewModel.isSuccess ? "결제가 완료되었습니다" : "결제에 실패했습니다")
            .font(.pretendard(.bold, size: 22))
            .foregroundStyle(Color.gray90)
    }

    func orderSummary(order: OrderDetail) -> some View {
        VStack(spacing: 0) {
            summaryRow(label: "액티비티", value: order.activity.title ?? "-")
            summaryRow(label: "날짜",    value: order.reservationItemName)
            summaryRow(label: "시간",    value: order.reservationItemTime)
            summaryRow(label: "인원",    value: "\(order.participantCount)명")

            Divider().padding(.vertical, 12)

            HStack {
                Text("결제 금액")
                    .font(.pretendard(.bold, size: 15))
                    .foregroundStyle(Color.gray90)
                Spacer()
                Text("\(order.totalPrice.formattedPrice)원")
                    .font(.pretendard(.bold, size: 18))
                    .foregroundStyle(Color.deepSeafoam)
            }
        }
        .padding(20)
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    func summaryRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.pretendard(.medium, size: 14))
                .foregroundStyle(Color.gray60)
            Spacer()
            Text(value)
                .font(.pretendard(.semiBold, size: 14))
                .foregroundStyle(Color.gray90)
        }
        .padding(.vertical, 6)
    }

    var errorMessage: some View {
        Text(viewModel.errorMessage ?? "알 수 없는 오류가 발생했습니다.")
            .font(.pretendard(.regular, size: 14))
            .foregroundStyle(Color.gray60)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 20)
    }

    var homeButton: some View {
        Button {
            coordinator.popToRoot()
        } label: {
            Text("홈으로 돌아가기")
                .font(.pretendard(.bold, size: 17))
                .foregroundStyle(Color.gray0)
                .frame(maxWidth: .infinity)
                .frame(height: 54)
                .background(Color.deepSeafoam)
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.bottom, 20)
    }
}

