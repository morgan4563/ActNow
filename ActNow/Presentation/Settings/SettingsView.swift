//
//  SettingsView.swift
//  ActNow
//

import SwiftUI

struct SettingsView: View {

    let viewModel: SettingsViewModel
    @State private var showLogoutAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                logoutRow
            }
            .padding(.top, 16)
        }
        .background(Color.gray15)
        .toolbar { navigationTitle }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .alert("로그아웃", isPresented: $showLogoutAlert) {
            Button("취소", role: .cancel) {}
            Button("로그아웃", role: .destructive) { viewModel.logout() }
        } message: {
            Text("정말 로그아웃 하시겠어요?")
        }
    }
}

// MARK: - Navigation

private extension SettingsView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("SETTINGS")
                .font(.paperlogy(.black, size: 14))
                .foregroundStyle(Color.deepSeafoam)
        }
    }
}

// MARK: - Rows

private extension SettingsView {

    var logoutRow: some View {
        Button {
            showLogoutAlert = true
        } label: {
            HStack {
                Text("로그아웃")
                    .font(.pretendard(.medium, size: 15))
                    .foregroundStyle(Color.rosyPunch)
                Spacer()
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 16))
                    .foregroundStyle(Color.rosyPunch)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .background(Color.gray0)
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.gray15)
                .frame(height: 1)
        }
    }
}
