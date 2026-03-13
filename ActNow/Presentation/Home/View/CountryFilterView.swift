//
//  CountryFilterView.swift
//  ActNow
//
//  Created by hyunMac on 3/12/26.
//

import SwiftUI

struct CountryFilterView: View {

    let selectedCountry: Country
    let onSelect: (Country) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(Country.allCases) { country in
                    countryChip(country)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
        }
    }

    private func countryChip(_ country: Country) -> some View {
        let isSelected = selectedCountry == country
        return Button {
            onSelect(country)
        } label: {
            HStack(spacing: 8) {
                Image(country.flagImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                Text(country.rawValue)
                    .font(.pretendard(isSelected ? .semiBold : .regular, size: 14))
                    .foregroundStyle(isSelected ? Color.blackSeafoam : Color.primary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.lightSeafoam : Color.white)
            }
            .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    CountryFilterView(selectedCountry: .korea) { _ in }
}
