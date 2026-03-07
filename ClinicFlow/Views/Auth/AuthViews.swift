//
//  AuthViews.swift
//  ClinicFlow
//
//  Created by COBSCCOMP242P-057 on 2026-03-01.
//

import SwiftUI

// MARK: - Welcome View
struct WelcomeView: View {
    @State private var showSignIn = false
    @State private var showSignUp = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hex: "#1A1A4E"), Color(hex: "#0A0A2E")],
                startPoint: .top, endPoint: .bottom
            ).ignoresSafeArea()

            Circle()
                .fill(Color.cfAccent.opacity(0.15))
                .frame(width: 300, height: 300)
                .offset(x: -80, y: -200)

            Circle()
                .fill(Color.cfTeal.opacity(0.1))
                .frame(width: 200, height: 200)
                .offset(x: 120, y: -150)

            VStack(spacing: 0) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.08))
                        .frame(width: 160, height: 160)
                    Circle()
                        .fill(Color.white.opacity(0.06))
                        .frame(width: 120, height: 120)
                    Image(systemName: "cross.circle.fill")
                        .font(.system(size: 70))
                        .foregroundColor(.white)
                }

                Spacer().frame(height: 40)

                Text("Clinic Flow")
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                Text("Navigate your healthcare journey")
                    .font(CFFont.regular(16))
                    .foregroundColor(.cfTextSecondary)
                    .padding(.top, 8)

                Spacer()

                VStack(spacing: CFSpacing.md) {
                    CFPrimaryButton("Sign In") { showSignIn = true }

                    Button {
                        showSignUp = true
                    } label: {
                        Text("Sign Up")
                            .font(CFFont.semibold(16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
                            .background(Color.white.opacity(0.12))
                            .cornerRadius(CFRadius.pill)
                    }

                    Text("Already have an account")
                        .font(CFFont.regular(14))
                        .foregroundColor(.cfTextSecondary)
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.bottom, 48)
            }
        }
        .fullScreenCover(isPresented: $showSignIn) { SignInView() }
        .fullScreenCover(isPresented: $showSignUp) { SignUpView() }
    }
}

// MARK: - Sign In View
struct SignInView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    @State private var email    = ""
    @State private var password = ""
    @State private var showForgotPassword = false
    @State private var showSignUp         = false

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color.cfTextDark)
                        .frame(width: 36, height: 36)
                        .background(Color.cfInputBG)
                        .clipShape(Circle())
                }
                .padding(.top, 60)
                .padding(.horizontal, CFSpacing.lg)

                VStack(alignment: .leading, spacing: CFSpacing.sm) {
                    Text("Sign In")
                        .font(CFFont.bold(28))
                        .foregroundColor(Color.cfTextDark)
                    Text("Welcome Back!")
                        .font(CFFont.semibold(20))
                        .foregroundColor(Color.cfTextDark)
                    Text("Sign in to continue")
                        .font(CFFont.regular(15))
                        .foregroundColor(.cfTextSecondary)
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, CFSpacing.xl)

                VStack(spacing: CFSpacing.md) {
                    CFTextField(placeholder: "Email or Phone Number", text: $email, keyboardType: .emailAddress)
                    CFTextField(placeholder: "Password", text: $password, isSecure: true)

                    HStack {
                        Spacer()
                        Button { showForgotPassword = true } label: {
                            Text("Forgot Password?")
                                .font(CFFont.medium(14))
                                .foregroundColor(Color.cfAccent)
                        }
                    }
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.top, CFSpacing.xl)

                Spacer().frame(height: CFSpacing.xl)

                CFPrimaryButton("Sign In", isLoading: authVM.isLoading) {
                    authVM.signIn(email: email, password: password)
                }
                .padding(.horizontal, CFSpacing.lg)

                HStack {
                    Text("─────────── or continue with ───────────")
                        .font(CFFont.regular(12))
                        .foregroundColor(.cfTextSecondary)
                }
                .padding(.vertical, CFSpacing.md)
                .padding(.horizontal, CFSpacing.lg)

                HStack(spacing: CFSpacing.md) {
                    AuthAltButton(title: "Phone Number", icon: "phone.fill")
                    AuthAltButton(title: "Face ID",      icon: "faceid")
                }
                .padding(.horizontal, CFSpacing.lg)

                Spacer()

                HStack {
                    Spacer()
                    Text("Didn't have an account?")
                        .font(CFFont.regular(14))
                        .foregroundColor(.cfTextSecondary)
                    Button { showSignUp = true } label: {
                        Text("Sign Up")
                            .font(CFFont.semibold(14))
                            .foregroundColor(Color.cfAccent)
                    }
                    Spacer()
                }
                .padding(.bottom, 40)
            }
        }
        .sheet(isPresented: $showForgotPassword) { ForgotPasswordView() }
        .fullScreenCover(isPresented: $showSignUp) { SignUpView() }
    }
}

// MARK: - Auth Alt Button
struct AuthAltButton: View {
    let title: String
    let icon: String

    var body: some View {
        Button {} label: {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                Text(title)
                    .font(CFFont.medium(14))
            }
            .foregroundColor(Color.cfTextDark)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .background(Color.cfInputBG)
            .cornerRadius(CFRadius.md)
        }
    }
}

// MARK: - Sign Up View
struct SignUpView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    @State private var fullName         = ""
    @State private var email            = ""
    @State private var phone            = ""
    @State private var dob              = ""
    @State private var password         = ""
    @State private var confirmPassword  = ""
    @State private var agreed           = false

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(Color.cfTextDark)
                            .frame(width: 36, height: 36)
                            .background(Color.cfInputBG)
                            .clipShape(Circle())
                    }
                    .padding(.top, 60)
                    .padding(.horizontal, CFSpacing.lg)

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Create Account")
                            .font(CFFont.bold(28))
                            .foregroundColor(Color.cfAccent)
                        Text("Join Clinic Flow")
                            .font(CFFont.semibold(16))
                            .foregroundColor(Color.cfTextDark)
                        Text("Create your account to get started")
                            .font(CFFont.regular(14))
                            .foregroundColor(.cfTextSecondary)
                    }
                    .padding(.horizontal, CFSpacing.lg)
                    .padding(.top, CFSpacing.xl)

                    VStack(spacing: CFSpacing.md) {
                        CFTextField(placeholder: "Full Name",        text: $fullName)
                        CFTextField(placeholder: "Email Address",    text: $email,   keyboardType: .emailAddress)
                        CFTextField(placeholder: "Phone Number",     text: $phone,   keyboardType: .phonePad)
                        CFTextField(placeholder: "mm/dd/yyyy",       text: $dob)
                        CFTextField(placeholder: "Create Password",  text: $password,        isSecure: true)
                        CFTextField(placeholder: "Confirm Password", text: $confirmPassword,  isSecure: true)

                        HStack(spacing: 8) {
                            Button { agreed.toggle() } label: {
                                Image(systemName: agreed ? "checkmark.square.fill" : "square")
                                    .foregroundColor(agreed ? Color.cfAccent : .cfTextSecondary)
                            }
                            (Text("I agree to the ")
                                .font(CFFont.regular(13))
                                .foregroundColor(.cfTextSecondary)
                            + Text("Terms & Conditions")
                                .font(CFFont.semibold(13))
                                .foregroundColor(Color.cfAccent))
                        }
                    }
                    .padding(.horizontal, CFSpacing.lg)
                    .padding(.top, CFSpacing.lg)

                    CFPrimaryButton("Create Account", isLoading: authVM.isLoading) {
                        authVM.signUp(fullName: fullName, email: email, phone: phone,
                                      dob: dob, password: password)
                    }
                    .padding(.horizontal, CFSpacing.lg)
                    .padding(.top, CFSpacing.lg)

                    HStack {
                        Spacer()
                        Text("Already have an account?")
                            .font(CFFont.regular(14))
                            .foregroundColor(.cfTextSecondary)
                        Button { dismiss() } label: {
                            Text("Sign In")
                                .font(CFFont.semibold(14))
                                .foregroundColor(Color.cfAccent)
                        }
                        Spacer()
                    }
                    .padding(.vertical, CFSpacing.lg)
                }
            }
        }
    }
}

// MARK: - Forgot Password View
struct ForgotPasswordView: View {
    @Environment(\.dismiss) var dismiss
    @State private var email = ""

    var body: some View {
        ZStack {
            Color.white.ignoresSafeArea()

            VStack(spacing: 0) {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(Color.cfTextDark)
                        .frame(width: 36, height: 36)
                        .background(Color.cfInputBG)
                        .clipShape(Circle())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 60)
                .padding(.horizontal, CFSpacing.lg)

                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.cfAccent.opacity(0.1))
                        .frame(width: 120, height: 120)
                    Image(systemName: "lock.fill")
                        .font(.system(size: 50))
                        .foregroundColor(Color.cfAccent)
                }

                VStack(spacing: CFSpacing.sm) {
                    Text("Forgot Password?")
                        .font(CFFont.bold(24))
                        .foregroundColor(Color.cfTextDark)

                    Text("Enter your email address and we'll send you instructions to reset your password.")
                        .font(CFFont.regular(14))
                        .foregroundColor(.cfTextSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, CFSpacing.xl)
                .padding(.top, CFSpacing.lg)

                Spacer()

                VStack(spacing: CFSpacing.md) {
                    CFTextField(placeholder: "Email Address", text: $email, keyboardType: .emailAddress)

                    CFPrimaryButton("Send Reset") { dismiss() }

                    Button { dismiss() } label: {
                        HStack {
                            Image(systemName: "arrow.left")
                            Text("Back to Sign In")
                        }
                        .font(CFFont.medium(14))
                        .foregroundColor(.cfTextSecondary)
                    }
                }
                .padding(.horizontal, CFSpacing.lg)
                .padding(.bottom, 48)
            }
        }
    }
}
