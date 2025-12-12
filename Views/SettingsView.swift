import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss

    // Security Settings
    @State private var biometricEnabled = true
    @State private var passcodeEnabled = true
    @State private var transactionNotifications = true
    @State private var securityAlerts = true

    // Appearance Settings
    @State private var darkModeEnabled = true
    @State private var animationsEnabled = true

    // Notification Settings
    @State private var pushNotifications = true
    @State private var emailNotifications = true
    @State private var achievementNotifications = true
    @State private var marketingNotifications = false

    // Privacy Settings
    @State private var shareAnalytics = false
    @State private var personalizedAds = false

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color.black,
                        Color(hex: "0A0A1F"),
                        Color(hex: "1A0A2E")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Security Section
                        settingsSection(title: "Security", icon: "lock.shield.fill") {
                            SettingsToggle(
                                title: "Face ID / Touch ID",
                                subtitle: "Use biometric authentication",
                                icon: "faceid",
                                isOn: $biometricEnabled,
                                accentColor: Color(hex: "00F5FF")
                            )

                            SettingsToggle(
                                title: "Passcode",
                                subtitle: "Require passcode for app access",
                                icon: "lock.fill",
                                isOn: $passcodeEnabled,
                                accentColor: Color(hex: "00F5FF")
                            )

                            SettingsToggle(
                                title: "Transaction Notifications",
                                subtitle: "Notify me of all transactions",
                                icon: "bell.badge.fill",
                                isOn: $transactionNotifications,
                                accentColor: Color(hex: "00F5FF")
                            )

                            SettingsToggle(
                                title: "Security Alerts",
                                subtitle: "Alert me of suspicious activity",
                                icon: "exclamationmark.shield.fill",
                                isOn: $securityAlerts,
                                accentColor: Color(hex: "FF6B6B")
                            )

                            SettingsButton(
                                title: "Change Password",
                                subtitle: "Update your account password",
                                icon: "key.fill",
                                action: { }
                            )
                        }

                        // Appearance Section
                        settingsSection(title: "Appearance", icon: "paintbrush.fill") {
                            SettingsToggle(
                                title: "Dark Mode",
                                subtitle: "Premium sci-fi dark theme",
                                icon: "moon.fill",
                                isOn: $darkModeEnabled,
                                accentColor: Color(hex: "7B2FF7")
                            )

                            SettingsToggle(
                                title: "Animations",
                                subtitle: "Enable interface animations",
                                icon: "sparkles",
                                isOn: $animationsEnabled,
                                accentColor: Color(hex: "7B2FF7")
                            )
                        }

                        // Notifications Section
                        settingsSection(title: "Notifications", icon: "bell.fill") {
                            SettingsToggle(
                                title: "Push Notifications",
                                subtitle: "Receive push notifications",
                                icon: "app.badge.fill",
                                isOn: $pushNotifications,
                                accentColor: Color(hex: "00F5FF")
                            )

                            SettingsToggle(
                                title: "Email Notifications",
                                subtitle: "Receive email updates",
                                icon: "envelope.fill",
                                isOn: $emailNotifications,
                                accentColor: Color(hex: "00F5FF")
                            )

                            SettingsToggle(
                                title: "Achievement Alerts",
                                subtitle: "Notify when unlocking achievements",
                                icon: "trophy.fill",
                                isOn: $achievementNotifications,
                                accentColor: Color(hex: "FFD700")
                            )

                            SettingsToggle(
                                title: "Marketing",
                                subtitle: "Receive promotional offers",
                                icon: "megaphone.fill",
                                isOn: $marketingNotifications,
                                accentColor: Color.gray
                            )
                        }

                        // Privacy Section
                        settingsSection(title: "Privacy", icon: "hand.raised.fill") {
                            SettingsToggle(
                                title: "Share Analytics",
                                subtitle: "Help improve the app",
                                icon: "chart.bar.fill",
                                isOn: $shareAnalytics,
                                accentColor: Color(hex: "4ECDC4")
                            )

                            SettingsToggle(
                                title: "Personalized Ads",
                                subtitle: "Show relevant advertisements",
                                icon: "rectangle.stack.badge.person.crop.fill",
                                isOn: $personalizedAds,
                                accentColor: Color.gray
                            )

                            SettingsButton(
                                title: "Privacy Policy",
                                subtitle: "View our privacy policy",
                                icon: "doc.text.fill",
                                action: { }
                            )
                        }

                        // Help & Support Section
                        settingsSection(title: "Help & Support", icon: "questionmark.circle.fill") {
                            SettingsButton(
                                title: "Help Center",
                                subtitle: "Browse help articles",
                                icon: "book.fill",
                                action: { }
                            )

                            SettingsButton(
                                title: "Contact Support",
                                subtitle: "Get help from our team",
                                icon: "message.fill",
                                action: { }
                            )

                            SettingsButton(
                                title: "Report a Problem",
                                subtitle: "Let us know about issues",
                                icon: "exclamationmark.bubble.fill",
                                action: { }
                            )
                        }

                        // About Section
                        settingsSection(title: "About", icon: "info.circle.fill") {
                            SettingsRow(
                                title: "Version",
                                subtitle: "1.0.0 (2025.12)",
                                icon: "app.fill"
                            )

                            SettingsButton(
                                title: "Terms of Service",
                                subtitle: "Read our terms",
                                icon: "doc.plaintext.fill",
                                action: { }
                            )

                            SettingsButton(
                                title: "Licenses",
                                subtitle: "Open source licenses",
                                icon: "checkmark.seal.fill",
                                action: { }
                            )
                        }

                        // Sign Out Button
                        Button(action: { }) {
                            HStack {
                                Image(systemName: "arrow.right.square.fill")
                                    .font(.title3)

                                Text("Sign Out")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.2))
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.red.opacity(0.5), lineWidth: 1)
                            )
                        }
                        .padding(.top, 8)
                    }
                    .padding()
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "00F5FF"))
                }
            }
        }
    }

    // MARK: - Settings Section

    @ViewBuilder
    private func settingsSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(Color(hex: "00F5FF"))

                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            .padding(.horizontal, 4)

            GlassCard {
                VStack(spacing: 0) {
                    content()
                }
            }
        }
    }
}

// MARK: - Settings Components

struct SettingsToggle: View {
    let title: String
    let subtitle: String
    let icon: String
    @Binding var isOn: Bool
    let accentColor: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(accentColor)
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(accentColor)
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
}

struct SettingsButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundColor(Color(hex: "00F5FF"))
                    .frame(width: 30)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.white)

                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 16)
        }
    }
}

struct SettingsRow: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(Color(hex: "00F5FF"))
                .frame(width: 30)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)

                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 16)
    }
}

#Preview {
    SettingsView()
}
