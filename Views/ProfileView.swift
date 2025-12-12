import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = ProfileViewModel()
    @State private var showingSettings = false
    @State private var showingNotifications = false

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
                        // Profile Header
                        profileHeader

                        // Quick Stats
                        quickStatsSection

                        // Account Cards
                        accountsSection

                        // Tier Benefits
                        tierBenefitsSection

                        // Gamification Summary
                        gamificationSection

                        // Logout Button
                        logoutSection
                    }
                    .padding()
                }
                .refreshable {
                    viewModel.refreshProfile()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Text("Profile")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: 16) {
                        Button(action: { showingNotifications = true }) {
                            ZStack {
                                Image(systemName: "bell.fill")
                                    .font(.title3)
                                    .foregroundColor(Color(hex: "00F5FF"))

                                // Notification badge
                                Circle()
                                    .fill(Color.red)
                                    .frame(width: 8, height: 8)
                                    .offset(x: 8, y: -8)
                            }
                        }

                        Button(action: { showingSettings = true }) {
                            Image(systemName: "gearshape.fill")
                                .font(.title3)
                                .foregroundColor(Color(hex: "00F5FF"))
                        }
                    }
                }
            }
            .sheet(isPresented: $showingSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showingNotifications) {
                NotificationCenterView()
            }
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        GlassCard {
            VStack(spacing: 16) {
                // Avatar with tier badge
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    viewModel.userTier.color.opacity(0.6),
                                    viewModel.userTier.color.opacity(0.2)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 100, height: 100)
                        .overlay(
                            Text(viewModel.userName.prefix(2).uppercased())
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(.white)
                        )
                        .overlay(
                            Circle()
                                .stroke(viewModel.userTier.color, lineWidth: 3)
                        )

                    // Tier badge
                    ZStack {
                        Circle()
                            .fill(Color.black)
                            .frame(width: 32, height: 32)

                        Image(systemName: viewModel.userTier.icon)
                            .font(.system(size: 16))
                            .foregroundColor(viewModel.userTier.color)
                    }
                }

                VStack(spacing: 8) {
                    Text(viewModel.userName)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    HStack {
                        Image(systemName: viewModel.userTier.icon)
                            .font(.caption)
                            .foregroundColor(viewModel.userTier.color)

                        Text(viewModel.userTier.rawValue)
                            .font(.subheadline)
                            .foregroundColor(viewModel.userTier.color)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(viewModel.userTier.color.opacity(0.2))
                    .cornerRadius(12)

                    Text("Member since \(formatMemberSince())")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Quick Stats

    private var quickStatsSection: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                ProfileStatCard(
                    title: "Total Balance",
                    value: viewModel.formattedTotalBalance,
                    icon: "dollarsign.circle.fill",
                    color: Color(hex: "00F5FF")
                )

                ProfileStatCard(
                    title: "Monthly Spending",
                    value: viewModel.formattedMonthlySpending,
                    icon: "arrow.down.circle.fill",
                    color: Color(hex: "FF6B6B")
                )
            }

            ProfileStatCard(
                title: "Savings Rate",
                value: viewModel.formattedSavingsRate,
                icon: "chart.line.uptrend.xyaxis.circle.fill",
                color: Color(hex: "4ECDC4"),
                fullWidth: true
            )
        }
    }

    // MARK: - Accounts Section

    private var accountsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Accounts")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            ForEach(viewModel.accounts) { account in
                AccountCardView(
                    accountType: account.type,
                    accountNumber: account.accountNumber,
                    balance: account.balance,
                    currency: account.currency,
                    icon: account.icon,
                    isActive: account.isActive
                )
            }
        }
    }

    // MARK: - Tier Benefits

    private var tierBenefitsSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "crown.fill")
                        .foregroundColor(viewModel.userTier.color)

                    Text("Your Benefits")
                        .font(.headline)
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 12) {
                    ForEach(viewModel.tierBenefits, id: \.title) { benefit in
                        HStack(spacing: 12) {
                            Image(systemName: benefit.icon)
                                .font(.system(size: 18))
                                .foregroundColor(Color(hex: "00F5FF"))
                                .frame(width: 30)

                            Text(benefit.title)
                                .font(.subheadline)
                                .foregroundColor(.white)

                            Spacer()

                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
        }
    }

    // MARK: - Gamification Section

    private var gamificationSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    Image(systemName: "trophy.fill")
                        .foregroundColor(Color(hex: "FFD700"))

                    Text("Achievements")
                        .font(.headline)
                        .foregroundColor(.white)

                    Spacer()

                    Text("\(viewModel.unlockedBadges) Unlocked")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                // Level Progress
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Level \(viewModel.currentLevel)")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)

                        Spacer()

                        Text("\(viewModel.totalPoints) pts")
                            .font(.caption)
                            .foregroundColor(Color(hex: "00F5FF"))
                    }

                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.white.opacity(0.1))
                                .frame(height: 8)

                            RoundedRectangle(cornerRadius: 10)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(hex: "00F5FF"),
                                            Color(hex: "7B2FF7")
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geometry.size.width * viewModel.levelProgress, height: 8)
                        }
                    }
                    .frame(height: 8)

                    Text("\(viewModel.pointsToNextLevel) points to Level \(viewModel.currentLevel + 1)")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                // Recent Achievements
                if !viewModel.achievements.isEmpty {
                    Divider()
                        .background(Color.white.opacity(0.2))

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Recent Achievements")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.white)

                        ForEach(viewModel.achievements.prefix(3)) { achievement in
                            HStack(spacing: 12) {
                                Image(systemName: achievement.icon)
                                    .font(.title3)
                                    .foregroundColor(Color(hex: "FFD700"))
                                    .frame(width: 40, height: 40)
                                    .background(Color(hex: "FFD700").opacity(0.2))
                                    .cornerRadius(10)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(achievement.title)
                                        .font(.subheadline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)

                                    Text(achievement.description)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }

                                Spacer()
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Logout Section

    private var logoutSection: some View {
        Button(action: {
            Task {
                await authViewModel.logout()
            }
        }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.title3)
                Text("Logout")
                    .font(.headline)
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.red.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(Color.red.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .padding(.top, 20)
        .padding(.bottom, 100) // Space for tab bar
    }

    // MARK: - Helper Methods

    private func formatMemberSince() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM yyyy"
        return formatter.string(from: viewModel.memberSince)
    }
}

// MARK: - Profile Stat Card Component

struct ProfileStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    var fullWidth: Bool = false

    var body: some View {
        GlassCard(cornerRadius: 16) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: icon)
                        .font(.title3)
                        .foregroundColor(color)

                    Spacer()
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.gray)

                    Text(value)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }
            .padding(16)
        }
        .frame(maxWidth: fullWidth ? .infinity : nil)
    }
}

#Preview {
    ProfileView()
        .environmentObject(AuthViewModel())
}
