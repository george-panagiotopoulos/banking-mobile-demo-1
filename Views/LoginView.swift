//
//  LoginView.swift
//  NexusBank
//
//  Biometric login screen with futuristic animations
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isAnimating: Bool = false
    @State private var showLoginFields: Bool = false

    var body: some View {
        ZStack {
            // Animated background
            BackgroundGradientView(isAnimating: $isAnimating)

            ScrollView {
                VStack(spacing: NexusTheme.Spacing.xl) {
                    Spacer()
                        .frame(height: 60)

                    // Logo and title
                    logoSection

                    Spacer()
                        .frame(height: 40)

                    // Biometric login button
                    biometricButton

                    // Divider
                    dividerSection

                    // Email/Password login
                    if showLoginFields {
                        loginFieldsSection
                    }

                    // Toggle login fields
                    toggleLoginButton

                    Spacer()
                }
                .padding(.horizontal, NexusTheme.Spacing.lg)
            }

            // Loading overlay
            if authViewModel.isLoading {
                LoadingOverlay()
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                isAnimating = true
            }
        }
    }

    // MARK: - Logo Section

    private var logoSection: some View {
        VStack(spacing: NexusTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(NexusTheme.Colors.cyanPurpleGradient)
                    .frame(width: 100, height: 100)
                    .neonGlow(color: NexusTheme.Colors.neonCyan, radius: 20)

                Image(systemName: "n.circle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 60, height: 60)
                    .foregroundColor(.white)
            }
            .scaleEffect(isAnimating ? 1.05 : 1.0)
            .animation(.easeInOut(duration: 2).repeatForever(autoreverses: true), value: isAnimating)

            Text("NEXUS BANK")
                .font(NexusTheme.Typography.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .neonGlow(color: NexusTheme.Colors.neonCyan)

            Text("The Future of Banking")
                .font(NexusTheme.Typography.callout)
                .foregroundColor(NexusTheme.Colors.textSecondary)
        }
    }

    // MARK: - Biometric Button

    private var biometricButton: some View {
        Button(action: {
            Task {
                await authViewModel.authenticateWithBiometrics()
            }
        }) {
            HStack(spacing: NexusTheme.Spacing.md) {
                Image(systemName: "faceid")
                    .font(.system(size: 24))

                Text("Login with Face ID")
            }
            .primaryButton()
        }
        .disabled(authViewModel.isLoading)
    }

    // MARK: - Divider

    private var dividerSection: some View {
        HStack {
            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(height: 1)

            Text("OR")
                .font(NexusTheme.Typography.caption)
                .foregroundColor(NexusTheme.Colors.textTertiary)
                .padding(.horizontal, NexusTheme.Spacing.sm)

            Rectangle()
                .fill(Color.white.opacity(0.2))
                .frame(height: 1)
        }
    }

    // MARK: - Login Fields

    private var loginFieldsSection: some View {
        VStack(spacing: NexusTheme.Spacing.md) {
            // Email field
            HStack {
                Image(systemName: "envelope")
                    .foregroundColor(NexusTheme.Colors.neonCyan)

                TextField("Email", text: $email)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                    .foregroundColor(.white)
            }
            .padding()
            .background(NexusTheme.Colors.cardBackground)
            .cornerRadius(NexusTheme.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.medium)
                    .stroke(NexusTheme.Colors.neonCyan.opacity(0.3), lineWidth: 1)
            )

            // Password field
            HStack {
                Image(systemName: "lock")
                    .foregroundColor(NexusTheme.Colors.neonPurple)

                SecureField("Password", text: $password)
                    .textContentType(.password)
                    .foregroundColor(.white)
            }
            .padding()
            .background(NexusTheme.Colors.cardBackground)
            .cornerRadius(NexusTheme.CornerRadius.medium)
            .overlay(
                RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.medium)
                    .stroke(NexusTheme.Colors.neonPurple.opacity(0.3), lineWidth: 1)
            )

            // Login button
            Button(action: {
                Task {
                    await authViewModel.authenticate(username: email, password: password)
                }
            }) {
                Text("Login")
                    .primaryButton(gradient: NexusTheme.Colors.purplePinkGradient)
            }
            .disabled(email.isEmpty || password.isEmpty || authViewModel.isLoading)

            // Forgot password
            Button(action: {}) {
                Text("Forgot Password?")
                    .font(NexusTheme.Typography.subheadline)
                    .foregroundColor(NexusTheme.Colors.neonCyan)
            }
        }
        .transition(.opacity.combined(with: .move(edge: .bottom)))
    }

    // MARK: - Toggle Login Button

    private var toggleLoginButton: some View {
        Button(action: {
            withAnimation(.spring()) {
                showLoginFields.toggle()
            }
        }) {
            Text(showLoginFields ? "Hide Login Options" : "Login with Email")
                .font(NexusTheme.Typography.callout)
                .foregroundColor(NexusTheme.Colors.textSecondary)
        }
    }
}

// MARK: - Background Gradient View

struct BackgroundGradientView: View {
    @Binding var isAnimating: Bool

    var body: some View {
        ZStack {
            NexusTheme.Colors.primaryBackground

            // Animated circles
            Circle()
                .fill(NexusTheme.Colors.neonCyan.opacity(0.1))
                .frame(width: 300, height: 300)
                .blur(radius: 50)
                .offset(x: isAnimating ? -100 : 100, y: isAnimating ? -200 : -300)

            Circle()
                .fill(NexusTheme.Colors.neonPurple.opacity(0.1))
                .frame(width: 250, height: 250)
                .blur(radius: 50)
                .offset(x: isAnimating ? 150 : -150, y: isAnimating ? 200 : 300)

            Circle()
                .fill(NexusTheme.Colors.neonGreen.opacity(0.05))
                .frame(width: 200, height: 200)
                .blur(radius: 40)
                .offset(x: isAnimating ? -50 : 50, y: isAnimating ? 300 : 200)
        }
        .ignoresSafeArea()
    }
}

// MARK: - Loading Overlay

struct LoadingOverlay: View {
    @State private var isRotating = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: NexusTheme.Spacing.md) {
                Circle()
                    .trim(from: 0, to: 0.7)
                    .stroke(NexusTheme.Colors.cyanPurpleGradient, lineWidth: 4)
                    .frame(width: 50, height: 50)
                    .rotationEffect(Angle(degrees: isRotating ? 360 : 0))
                    .animation(.linear(duration: 1).repeatForever(autoreverses: false), value: isRotating)
                    .onAppear {
                        isRotating = true
                    }

                Text("Authenticating...")
                    .font(NexusTheme.Typography.callout)
                    .foregroundColor(.white)
            }
            .padding(NexusTheme.Spacing.xl)
            .glassmorphicCard()
        }
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
