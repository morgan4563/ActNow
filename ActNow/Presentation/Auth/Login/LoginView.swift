//
//  LoginView.swift
//  ActNow
//
//  Created by hyunMac on 3/11/26.
//

import SwiftUI
import RxCocoa

struct LoginView: View {

    @Bindable var viewModel: LoginViewModel
    @Environment(AuthCoordinator.self) private var authCoordinator

    var body: some View {
        ZStack {
            backgroundGradient

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    logoSection
                        .padding(.top, 80)

                    subtitleSection
                        .padding(.top, 12)

                    formSection
                        .padding(.top, 48)

                    socialLoginSection
                        .padding(.top, 36)
                        .padding(.bottom, 40)
                }
                .padding(.horizontal, 28)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .navigationBarHidden(true)
        .alert(
            "로그인 실패",
            isPresented: Binding(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )
        ) {
            Button("확인") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }
}

// MARK: - Background

private extension LoginView {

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
}

// MARK: - Logo

private extension LoginView {

    var logoSection: some View {
        VStack(spacing: 20) {
            // 앱 아이콘
            Image("app-logo")
                .resizable()
                .scaledToFill()
                .frame(width: 100, height: 100)
                .clipShape(RoundedRectangle(cornerRadius: 24))
                .shadow(color: Color.deepSeafoam.opacity(0.3), radius: 12, x: 0, y: 6)

            // 앱 이름
            Text("ACT NOW")
                .font(.paperlogy(.black, size: 32))
                .foregroundStyle(Color.blackSeafoam)
        }
    }

    var subtitleSection: some View {
        Text("지금, 새로운 액티비티를 시작하세요")
            .font(.pretendard(.medium, size: 15))
            .foregroundStyle(Color.gray60)
    }
}

// MARK: - Form

private extension LoginView {

    var formSection: some View {
        VStack(spacing: 16) {
            emailField
            passwordField
            loginButton
                .padding(.top, 4)
            signUpButton
        }
    }

    var emailField: some View {
        HStack(spacing: 12) {
            Image(systemName: "envelope")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Color.deepSeafoam)
                .frame(width: 20)

            TextField("이메일", text: $viewModel.email)
                .font(.pretendard(.regular, size: 15))
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gray30, lineWidth: 1)
        }
    }

    var passwordField: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock")
                .font(.system(size: 16, weight: .medium))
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
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(Color.gray0)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay {
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gray30, lineWidth: 1)
        }
    }

    var loginButton: some View {
        Button(action: { viewModel.login() }) {
            ZStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("로그인")
                        .font(.pretendard(.bold, size: 16))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(
                        viewModel.isLoginEnabled
                            ? Color.blackSeafoam
                            : Color.gray45
                    )
            )
            .animation(.easeInOut(duration: 0.2), value: viewModel.isLoginEnabled)
        }
        .disabled(!viewModel.isLoginEnabled || viewModel.isLoading)
    }

    var signUpButton: some View {
        HStack(spacing: 4) {
            Text("계정이 없으신가요?")
                .font(.pretendard(.regular, size: 13))
                .foregroundStyle(Color.gray60)

            Button {
                authCoordinator.pushSignUp()
            } label: {
                Text("회원가입")
                    .font(.pretendard(.semiBold, size: 13))
                    .foregroundStyle(Color.blackSeafoam)
            }
        }
        .padding(.top, 4)
    }
}

// MARK: - Social Login

private extension LoginView {

    var socialLoginSection: some View {
        VStack(spacing: 14) {
            orDivider
            kakaoLoginButton
            appleLoginButton
        }
    }

    var orDivider: some View {
        HStack(spacing: 14) {
            Rectangle()
                .fill(Color.gray30)
                .frame(height: 0.5)

            Text("또는")
                .font(.pretendard(.regular, size: 12))
                .foregroundStyle(Color.gray60)
                .fixedSize()

            Rectangle()
                .fill(Color.gray30)
                .frame(height: 0.5)
        }
        .padding(.bottom, 4)
    }

    var kakaoLoginButton: some View {
        Button {
            viewModel.kakaoLogin()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "message.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(Color(hex: "3A1D1D"))

                Text("카카오로 계속하기")
                    .font(.pretendard(.semiBold, size: 15))
                    .foregroundStyle(Color(hex: "3A1D1D"))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(hex: "FEE500"))
            )
        }
    }

    var appleLoginButton: some View {
        Button {
            viewModel.appleLogin()
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 18))
                    .foregroundStyle(.white)

                Text("Apple로 계속하기")
                    .font(.pretendard(.semiBold, size: 15))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.gray90)
            )
        }
    }
}
