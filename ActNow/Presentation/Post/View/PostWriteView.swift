//
//  PostWriteView.swift
//  ActNow
//

import SwiftUI
import PhotosUI

struct PostWriteView: View {

    @Bindable var viewModel: PostWriteViewModel

    @Environment(HomeCoordinator.self) private var coordinator
    @FocusState private var focusedField: Field?

    private enum Field { case title, content }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                filterRow
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 24)

                titleField
                    .padding(.horizontal, 20)

                contentFieldDivider
                    .padding(.horizontal, 20)

                contentField
                    .padding(.horizontal, 20)

                photoFieldSection
                    .padding(.top, 8)

                errorLabel
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)
            }
        }
        .scrollIndicators(.hidden)
        .background(Color.gray15)
        .toolbar {
            navigationTitle
            submitToolbarItem
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .overlay { loadingOverlay }
        .onChange(of: viewModel.selectedItems) { viewModel.onPhotoPickerChanged() }
        .onChange(of: viewModel.isSuccess) { _, newValue in
            if newValue { coordinator.pop() }
        }
        .onTapGesture { focusedField = nil }
    }
}

// MARK: - Navigation

private extension PostWriteView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text(viewModel.isEditMode ? "게시글 수정" : "게시글 작성")
                .font(.paperlogy(.black, size: 14))
                .foregroundStyle(Color.deepSeafoam)
        }
    }
}

// MARK: - Toolbar

extension PostWriteView {

    var submitToolbarItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button(viewModel.isEditMode ? "저장" : "등록") { viewModel.submit() }
                .font(.pretendard(.semiBold, size: 15))
                .foregroundStyle(viewModel.isValid ? Color.deepSeafoam : Color.gray45)
                .disabled(!viewModel.isValid || viewModel.isSubmitting)
        }
    }
}

// MARK: - Subviews

private extension PostWriteView {

    // ──────────────────────────────────────
    // Loading
    // ──────────────────────────────────────

    @ViewBuilder
    var loadingOverlay: some View {
        if viewModel.isSubmitting {
            Color.black.opacity(0.3).ignoresSafeArea()
            ProgressView().tint(.white)
        }
    }

    // ──────────────────────────────────────
    // Filter Row
    // ──────────────────────────────────────

    var filterRow: some View {
        HStack(spacing: 10) {
            countryMenu
            categoryMenu
            Spacer()
        }
    }

    var countryMenu: some View {
        Menu {
            ForEach(Country.allCases) { country in
                Button(country.rawValue) { viewModel.selectedCountry = country }
            }
        } label: {
            HStack(spacing: 6) {
                Image(viewModel.selectedCountry.flagImage)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                Text(viewModel.selectedCountry.rawValue)
                    .font(.pretendard(.semiBold, size: 13))
                    .foregroundStyle(Color.gray90)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color.gray60)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Color.gray0, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.gray30, lineWidth: 1))
        }
        // Menu 선택 시 레이블 즉시 갱신
        .id(viewModel.selectedCountry)
    }

    var categoryMenu: some View {
        Menu {
            ForEach(ActivityCategory.allCases) { category in
                Button(category.rawValue) { viewModel.selectedCategory = category }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: "tag.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.deepSeafoam)
                Text(viewModel.selectedCategory.rawValue)
                    .font(.pretendard(.semiBold, size: 13))
                    .foregroundStyle(Color.gray90)
                Image(systemName: "chevron.down")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color.gray60)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(Color.gray0, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.gray30, lineWidth: 1))
        }
        // Menu 선택 시 레이블 즉시 갱신
        .id(viewModel.selectedCategory)
    }

    // ──────────────────────────────────────
    // Title Field
    // ──────────────────────────────────────

    var titleField: some View {
        VStack(alignment: .leading, spacing: 6) {
            fieldLabel("제목")
            TextField("게시글 제목을 입력해주세요", text: $viewModel.title)
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray90)
                .focused($focusedField, equals: .title)
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(Color.gray0, in: RoundedRectangle(cornerRadius: 12))
        }
    }

    var contentFieldDivider: some View {
        Color.gray15
            .frame(height: 20)
    }

    // ──────────────────────────────────────
    // Content Field
    // ──────────────────────────────────────

    var contentField: some View {
        VStack(alignment: .leading, spacing: 6) {
            fieldLabel("내용")
            ZStack(alignment: .topLeading) {
                TextEditor(text: $viewModel.content)
                    .font(.pretendard(.regular, size: 14))
                    .foregroundStyle(Color.gray90)
                    .focused($focusedField, equals: .content)
                    .frame(minHeight: 180)
                    .padding(10)
                    // 흰색 기본 배경 제거
                    .scrollContentBackground(.hidden)
                    .background(Color.gray0, in: RoundedRectangle(cornerRadius: 12))
                if viewModel.content.isEmpty {
                    Text("여행 경험을 자유롭게 공유해보세요.")
                        .font(.pretendard(.regular, size: 14))
                        .foregroundStyle(Color.gray45)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 18)
                        .allowsHitTesting(false)
                }
            }
        }
    }

    // ──────────────────────────────────────
    // Photo Field
    // ──────────────────────────────────────

    var photoFieldSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                fieldLabel("사진 첨부")
                Text("최대 3장")
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.gray45)
            }
            .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    photoPickerButton
                    ForEach(Array(viewModel.selectedImages.enumerated()), id: \.offset) { index, image in
                        selectedPhotoCell(image: image, index: index)
                    }
                }
                // 보더가 잘리지 않도록 패딩 확보
                .padding(.horizontal, 20)
                .padding(.vertical, 4)
            }
        }
        .padding(.bottom, 20)
    }

    var photoPickerButton: some View {
        PhotosPicker(
            selection: $viewModel.selectedItems,
            maxSelectionCount: 3,
            matching: .images
        ) {
            VStack(spacing: 6) {
                Image(.camera)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color.deepSeafoam)
                Text("\(viewModel.selectedImages.count)/3")
                    .font(.pretendard(.medium, size: 12))
                    .foregroundStyle(Color.gray60)
            }
            .frame(width: 80, height: 80)
            .background(Color.gray0, in: RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .strokeBorder(
                        Color.deepSeafoam.opacity(0.5),
                        style: StrokeStyle(lineWidth: 1.5, dash: [5, 3])
                    )
            )
        }
        // selectedPhotoCell 과 동일한 top 여백으로 높이 통일
        .padding(.top, 10)
    }

    func selectedPhotoCell(image: UIImage, index: Int) -> some View {
        // clipShape 이후 overlay는 clip 영역 밖으로 나가도 잘리지 않음
        Image(uiImage: image)
            .resizable()
            .scaledToFill()
            .frame(width: 80, height: 80)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(alignment: .topTrailing) {
                Button {
                    viewModel.removePhoto(at: index)
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundStyle(Color.gray0)
                        .frame(width: 20, height: 20)
                        .background(Color.gray90, in: Circle())
                }
                .offset(x: 6, y: -6)
            }
            // X 버튼 상단 공간 확보 + photoPickerButton 과 높이 통일
            .padding(.top, 10)
    }

    // ──────────────────────────────────────
    // Error
    // ──────────────────────────────────────

    @ViewBuilder
    var errorLabel: some View {
        if let msg = viewModel.errorMessage {
            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.circle")
                    .font(.system(size: 13))
                Text(msg)
                    .font(.pretendard(.regular, size: 13))
            }
            .foregroundStyle(Color.rosyPunch)
            .frame(maxWidth: .infinity)
            .padding(.top, 4)
        }
    }

    // ──────────────────────────────────────
    // Helpers
    // ──────────────────────────────────────

    func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.pretendard(.semiBold, size: 13))
            .foregroundStyle(Color.gray60)
    }
}
