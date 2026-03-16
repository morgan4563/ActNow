//
//  SettingsView.swift
//  ActNow
//

import SwiftUI

struct SettingsView: View {

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // TODO: - 설정 항목 구현
                Text("설정")
                    .font(.pretendard(.medium, size: 15))
                    .foregroundStyle(Color.gray60)
                    .padding(.top, 80)
            }
        }
        .background(Color.gray15)
        .toolbar { navigationTitle }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

private extension SettingsView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("SETTINGS")
                .font(.paperlogy(.black, size: 14))
                .foregroundStyle(Color.deepSeafoam)
        }
    }
}
