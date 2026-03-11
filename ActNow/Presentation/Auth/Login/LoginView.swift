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
        ScrollView {
            VStack(spacing: 0) {
                logoSection
                    .padding(.top, 60)

                formSection
                    .padding(.top, 48)

                socialLoginSection
                    .padding(.top, 32)
                    .padding(.bottom, 40)
            }
            .padding(.horizontal, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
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

// MARK: - Logo

private extension LoginView {

    var logoSection: some View {
        VStack(spacing: 16) {
            RoundedRectangle(cornerRadius: 28)
                .fill(Color.lightSeafoam)
                .frame(width: 120, height: 120)
                .overlay {
                    // TODO: 앱 이미지로 교체
                    Image(systemName: "figure.skiing.downhill")
                        .font(.system(size: 52))
                        .foregroundStyle(Color.blackSeafoam)
                }

            Text("ActNow")
                .font(.system(size: 28, weight: .bold))
                .foregroundStyle(Color.blackSeafoam)
        }
    }
}

// MARK: - Form

private extension LoginView {

    var formSection: some View {
        VStack(spacing: 14) {
            emailField
            passwordField
            loginButton
            signUpButton
        }
    }

    var emailField: some View {
        HStack(spacing: 12) {
            Image(systemName: "envelope")
                .foregroundStyle(Color.deepSeafoam)
                .frame(width: 20)

            TextField("이메일", text: Binding(
                get: { viewModel.input.email.value },
                set: { viewModel.input.email.accept($0) }
            ))
            .keyboardType(.emailAddress)
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.lightSeafoam.opacity(0.4))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.deepSeafoam.opacity(0.5), lineWidth: 1)
        }
    }

    var passwordField: some View {
        HStack(spacing: 12) {
            Image(systemName: "lock")
                .foregroundStyle(Color.deepSeafoam)
                .frame(width: 20)

            Group {
                if viewModel.isPasswordVisible {
                    TextField("비밀번호", text: Binding(
                        get: { viewModel.input.password.value },
                        set: { viewModel.input.password.accept($0) }
                    ))
                } else {
                    SecureField("비밀번호", text: Binding(
                        get: { viewModel.input.password.value },
                        set: { viewModel.input.password.accept($0) }
                    ))
                }
            }
            .autocorrectionDisabled()
            .textInputAutocapitalization(.never)

            Button {
                viewModel.isPasswordVisible.toggle()
            } label: {
                Image(systemName: viewModel.isPasswordVisible ? "eye.slash" : "eye")
                    .foregroundStyle(Color.deepSeafoam)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 52)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.lightSeafoam.opacity(0.4))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.deepSeafoam.opacity(0.5), lineWidth: 1)
        }
    }

    var loginButton: some View {
        Button(action: { viewModel.input.loginTap.accept(()) }) {
            ZStack {
                if viewModel.isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("로그인")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        viewModel.isLoginEnabled
                            ? Color.blackSeafoam
                            : Color.deepSeafoam.opacity(0.5)
                    )
            )
            .animation(.easeInOut(duration: 0.15), value: viewModel.isLoginEnabled)
        }
        .disabled(!viewModel.isLoginEnabled || viewModel.isLoading)
        .padding(.top, 8)
    }

    var signUpButton: some View {
        Button {
            authCoordinator.pushSignUp()
        } label: {
            Text("회원가입")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.blackSeafoam)
                .underline()
        }
        .padding(.top, 4)
    }
}

// MARK: - Social Login

private extension LoginView {

    var socialLoginSection: some View {
        VStack(spacing: 14) {
            divider
            kakaoLoginButton
            appleLoginButton
        }
    }

    var divider: some View {
        HStack(spacing: 12) {
            Rectangle()
                .fill(Color.gray.opacity(0.25))
                .frame(height: 1)

            Text("또는")
                .font(.system(size: 13))
                .foregroundStyle(.gray)
                .fixedSize()

            Rectangle()
                .fill(Color.gray.opacity(0.25))
                .frame(height: 1)
        }
    }

    var kakaoLoginButton: some View {
        Button {
            // TODO: Kakao Login
        } label: {
            HStack(spacing: 8) {
                // TODO: 카카오 공식 로고 이미지로 교체
                Image(systemName: "message.fill")
                    .foregroundStyle(Color(hex: "3A1D1D"))

                Text("카카오로 계속하기")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Color(hex: "3A1D1D"))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(hex: "FEE500"))
            )
        }
    }

    var appleLoginButton: some View {
        Button {
            // TODO: Apple Login
        } label: {
            HStack(spacing: 8) {
                Image(systemName: "apple.logo")
                    .foregroundStyle(.white)

                Text("Apple로 계속하기")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(.white)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(.black)
            )
        }
    }
}
