//
//  SignUpView.swift
//  ActNow
//
//  Created by hyunMac on 3/25/26.
//

import SwiftUI

struct SignUpView: View {

    @Bindable var viewModel: SignUpViewModel
    @Environment(AuthCoordinator.self) private var authCoordinator

    var body: some View {
        ZStack {
            backgroundGradient

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    headerSection
                        .padding(.top, 20)

                    formSection
                        .padding(.top, 36)
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 28)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar { backButton }
        .alert("회원가입 실패", isPresented: Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("확인") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .alert("완료", isPresented: Binding(
            get: { viewModel.signUpSuccessMessage != nil },
            set: { if !$0 { viewModel.signUpSuccessMessage = nil } }
        )) {
            Button("로그인하러 가기") {
                viewModel.signUpSuccessMessage = nil
                authCoordinator.pop()
            }
        } message: {
            Text(viewModel.signUpSuccessMessage ?? "")
        }
    }
}

// MARK: - Background & Navigation

private extension SignUpView {

    var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color.lightSeafoam.opacity(0.3),
                Color.gray0,
                Color.gray0
            ],
            startPoint: .top,
            endPoint: .center
        )
        .ignoresSafeArea()
    }

    var backButton: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button {
                authCoordinator.pop()
            } label: {
                Image(.chevron)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(Color.gray90)
            }
        }
    }
}

// MARK: - Header

private extension SignUpView {

    var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("회원가입")
                .font(.paperlogy(.bold, size: 28))
                .foregroundStyle(Color.gray90)

            Text("ActNow와 함께 새로운 액티비티를 시작하세요")
                .font(.pretendard(.regular, size: 14))
                .foregroundStyle(Color.gray60)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Form

private extension SignUpView {

    var formSection: some View {
        VStack(spacing: 24) {
            emailSection
            passwordSection
            passwordConfirmSection
            nickSection
            phoneSection
            signUpButton
                .padding(.top, 8)
        }
    }

    // MARK: 이메일

    var emailSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            fieldLabel("이메일")

            HStack(spacing: 10) {
                fieldContainer {
                    HStack(spacing: 12) {
                        Image(systemName: "envelope")
                            .font(.system(size: 15, weight: .medium))
                            .foregroundStyle(Color.deepSeafoam)
                            .frame(width: 20)

                        TextField("example@email.com", text: $viewModel.email)
                            .font(.pretendard(.regular, size: 15))
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                            .onChange(of: viewModel.email) { _, _ in
                                viewModel.resetEmailValidation()
                            }
                    }
                }

                Button {
                    viewModel.validateEmail()
                } label: {
                    Text("중복확인")
                        .font(.pretendard(.semiBold, size: 13))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 14)
                        .frame(height: 48)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.blackSeafoam)
                        )
                }
            }

            if let message = viewModel.emailValidationMessage {
                Text(message)
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(viewModel.isEmailValid ? Color.blackSeafoam : Color.rosyPunch)
            }
        }
    }

    // MARK: 비밀번호

    var passwordSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            fieldLabel("비밀번호")

            fieldContainer {
                HStack(spacing: 12) {
                    Image(systemName: "lock")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.deepSeafoam)
                        .frame(width: 20)

                    Group {
                        if viewModel.isPasswordVisible {
                            TextField("비밀번호", text: $viewModel.password)
                        } else {
                            SecureField("비밀번호", text: $viewModel.password)
                        }
                    }
                    .font(.pretendard(.regular, size: 15))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)

                    Button {
                        viewModel.isPasswordVisible.toggle()
                    } label: {
                        Image(systemName: viewModel.isPasswordVisible ? "eye.slash" : "eye")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.gray60)
                    }
                }
            }
        }
    }

    // MARK: 비밀번호 확인

    var passwordConfirmSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            fieldLabel("비밀번호 확인")

            fieldContainer {
                HStack(spacing: 12) {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.deepSeafoam)
                        .frame(width: 20)

                    Group {
                        if viewModel.isPasswordVisible {
                            TextField("비밀번호 확인", text: $viewModel.passwordConfirm)
                        } else {
                            SecureField("비밀번호 확인", text: $viewModel.passwordConfirm)
                        }
                    }
                    .font(.pretendard(.regular, size: 15))
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                }
            }

            if let message = viewModel.passwordMismatchMessage {
                Text(message)
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.rosyPunch)
            }
        }
    }

    // MARK: 닉네임

    var nickSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            fieldLabel("닉네임")

            fieldContainer {
                HStack(spacing: 12) {
                    Image(systemName: "person")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.deepSeafoam)
                        .frame(width: 20)

                    TextField("닉네임을 입력해주세요", text: $viewModel.nick)
                        .font(.pretendard(.regular, size: 15))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                }
            }
        }
    }

    // MARK: 전화번호

    var phoneSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                fieldLabel("전화번호")
                Text("(선택)")
                    .font(.pretendard(.regular, size: 12))
                    .foregroundStyle(Color.gray60)
            }

            fieldContainer {
                HStack(spacing: 12) {
                    Image(systemName: "phone")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Color.deepSeafoam)
                        .frame(width: 20)

                    TextField("010-0000-0000", text: $viewModel.phoneNum)
                        .font(.pretendard(.regular, size: 15))
                        .keyboardType(.phonePad)
                }
            }
        }
    }

    // MARK: 가입 버튼

    var signUpButton: some View {
        Button(action: { viewModel.signUp() }) {
            ZStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("가입하기")
                        .font(.pretendard(.bold, size: 16))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        viewModel.isSignUpEnabled
                            ? Color.blackSeafoam
                            : Color.gray45
                    )
            )
            .animation(.easeInOut(duration: 0.2), value: viewModel.isSignUpEnabled)
        }
        .disabled(!viewModel.isSignUpEnabled || viewModel.isLoading)
    }
}

// MARK: - Reusable Components

private extension SignUpView {

    func fieldLabel(_ text: String) -> some View {
        Text(text)
            .font(.pretendard(.semiBold, size: 13))
            .foregroundStyle(Color.gray75)
    }

    func fieldContainer<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        content()
            .padding(.horizontal, 16)
            .frame(height: 48)
            .frame(maxWidth: .infinity)
            .background(Color.gray0)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay {
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.gray30, lineWidth: 1)
            }
    }
}
