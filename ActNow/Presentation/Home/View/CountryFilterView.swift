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
            guard !isSelected else { return }
            onSelect(country)
        } label: {
            HStack(spacing: 0) {
                Image(country.flagImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 48, height: 48)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .padding(.leading, 8)

                Text(country.rawValue)
                    .font(.pretendard(isSelected ? .bold : .medium, size: 13))
                    .foregroundStyle(isSelected ? Color.deepSeafoam : Color.gray75)
                    .frame(maxWidth: .infinity)
            }
            .frame(width: 132, height: 52)
            .background(
                isSelected ? Color.lightSeafoam : Color.gray0,
                in: RoundedRectangle(cornerRadius: 8)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .strokeBorder(
                        isSelected ? Color.deepSeafoam : Color.gray30,
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .animation(.easeInOut(duration: 0.15), value: selectedCountry)
    }
}

#Preview {
    VStack(spacing: 16) {
        CountryFilterView(selectedCountry: .korea)   { _ in }
        CountryFilterView(selectedCountry: .japan)   { _ in }
    }
    .padding()
    .background(Color.gray15)
}
