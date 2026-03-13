//
//  CategoryFilterView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

struct CategoryFilterView: View {

    let selectedCategory: ActivityCategory?
    let onSelect: (ActivityCategory) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(ActivityCategory.allCases) { category in
                    categoryChip(category)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 4)
        }
    }

    private func categoryChip(_ category: ActivityCategory) -> some View {
        let isSelected = selectedCategory == category
        return Button {
            onSelect(category)
        } label: {
            Text(category.rawValue)
                .font(.pretendard(isSelected ? .semiBold : .regular, size: 13))
                .foregroundStyle(isSelected ? .white : Color.primary.opacity(0.75))
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(isSelected ? Color.blackSeafoam : Color.clear)
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            isSelected ? Color.clear : Color.gray.opacity(0.35),
                            lineWidth: 1
                        )
                }
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CategoryFilterView(selectedCategory: nil) { _ in }
}
