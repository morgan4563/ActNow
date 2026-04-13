//
//  SearchView.swift
//  ActNow
//

import SwiftUI

struct SearchView: View {

    let viewModel: SearchViewModel
    var onActivityTapped: ((String) -> Void)? = nil
    var onPostTapped: ((String) -> Void)? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // 검색바 + 토글
                searchHeaderSection
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 20)

                // 결과 or 상태
                resultSection
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
            }
        }
        .scrollIndicators(.hidden)
        .background(Color.gray15)
        .toolbar { navigationTitle }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(Color.gray15, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

// MARK: - Navigation

private extension SearchView {

    var navigationTitle: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("SEARCH")
                .font(.paperlogy(.black, size: 14))
                .foregroundStyle(Color.deepSeafoam)
        }
    }
}

// MARK: - Search Header

private extension SearchView {

    var searchHeaderSection: some View {
        VStack(spacing: 14) {
            searchBar
            modeToggle
        }
    }

    // MARK: 검색바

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
                Text("액티비티 또는 게시글을 검색해보세요.")
                    .font(.pretendard(.medium, size: 14))
                    .foregroundColor(Color.gray60)
            )
            .font(.pretendard(.medium, size: 14))
            .foregroundStyle(Color.gray90)
            .submitLabel(.search)
            .onSubmit { viewModel.search() }

            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.gray45)
                        .font(.system(size: 16))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gray0, in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Color.deepSeafoam, lineWidth: 1))
    }

    // MARK: 모드 토글

    var modeToggle: some View {
        HStack(spacing: 8) {
            ForEach([SearchMode.activity, SearchMode.post], id: \.label) { mode in
                let isActive = viewModel.searchMode == mode
                Button {
                    viewModel.switchMode(mode)
                } label: {
                    Text(mode.label)
                        .font(.pretendard(.semiBold, size: 13))
                        .foregroundStyle(isActive ? Color.gray0 : Color.deepSeafoam)
                        .padding(.horizontal, 20)
                        .padding(.vertical, 8)
                        .background(
                            isActive ? Color.deepSeafoam : Color.clear,
                            in: Capsule()
                        )
                        .overlay(Capsule().strokeBorder(Color.deepSeafoam, lineWidth: 1))
                }
                .animation(.easeInOut(duration: 0.15), value: viewModel.searchMode)
            }
            Spacer()
        }
    }
}

// MARK: - Result Section

private extension SearchView {

    @ViewBuilder
    var resultSection: some View {
        if viewModel.isLoading {
            skeletonList
        } else if !viewModel.hasSearched {
            emptyPromptView
        } else if viewModel.isEmpty {
            noResultView
        } else {
            switch viewModel.searchMode {
            case .activity: activityResultList
            case .post:     postResultList
            }
        }
    }

    // MARK: 액티비티 결과

    var activityResultList: some View {
        VStack(spacing: 10) {
            resultHeader(count: viewModel.activityResults.count, label: "액티비티")
            ForEach(viewModel.activityResults) { activity in
                Button { onActivityTapped?(activity.id) } label: {
                    SearchActivityCardView(activity: activity)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: 게시글 결과

    var postResultList: some View {
        VStack(spacing: 10) {
            resultHeader(count: viewModel.postResults.count, label: "게시글")
            ForEach(viewModel.postResults) { post in
                Button { onPostTapped?(post.id) } label: {
                    SearchPostCardView(post: post)
                }
                .buttonStyle(.plain)
            }
        }
    }

    func resultHeader(count: Int, label: String) -> some View {
        HStack {
            Text("검색 결과")
                .font(.pretendard(.bold, size: 14))
                .foregroundStyle(Color.gray90)
            Text("\(count)개의 \(label)")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray60)
            Spacer()
        }
        .padding(.bottom, 4)
    }

    // MARK: 상태 뷰

    var emptyPromptView: some View {
        VStack(spacing: 12) {
            Image(.magnifierEmpty)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundStyle(Color.gray30)
            Text("검색어를 입력해보세요.")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray60)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    var noResultView: some View {
        VStack(spacing: 12) {
            Image(.magnifierEmpty)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: 48, height: 48)
                .foregroundStyle(Color.gray30)
            Text("검색 결과가 없어요.")
                .font(.pretendard(.medium, size: 15))
                .foregroundStyle(Color.gray60)
            Text("다른 키워드로 검색해보세요.")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray45)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 80)
    }

    var skeletonList: some View {
        VStack(spacing: 10) {
            ForEach(0..<4, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.lightSeafoam.opacity(0.4))
                    .frame(maxWidth: .infinity)
                    .frame(height: 108)
            }
        }
    }
}
