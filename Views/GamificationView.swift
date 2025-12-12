//
//  GamificationView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct GamificationView: View {
    @StateObject private var viewModel = GamificationViewModel()
    @State private var selectedTab = 0
    @State private var showingAchievements = false
    @State private var showingChallenges = false
    @State private var showingLeaderboard = false
    @State private var showingRewardsStore = false
    @State private var animatePoints = false

    var body: some View {
        ZStack {
            // Sci-fi gradient background
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.05, blue: 0.2),
                    Color(red: 0.05, green: 0.1, blue: 0.2)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            // Animated background particles
            GeometryReader { geometry in
                ForEach(0..<20, id: \.self) { i in
                    Circle()
                        .fill(Color.cyan.opacity(0.1))
                        .frame(width: CGFloat.random(in: 2...6))
                        .position(
                            x: CGFloat.random(in: 0...geometry.size.width),
                            y: CGFloat.random(in: 0...geometry.size.height)
                        )
                        .modifier(FloatingParticle(duration: Double.random(in: 3...8)))
                }
            }

            ScrollView {
                VStack(spacing: 24) {
                    // Header with level and points
                    headerSection

                    // Streak cards
                    streaksSection

                    // Badge showcase carousel
                    badgeShowcaseSection

                    // Active challenges preview
                    activeChallengesSection

                    // Leaderboard preview
                    leaderboardPreviewSection

                    Spacer(minLength: 100)
                }
                .padding()
            }

            // XP gain animation overlay
            if viewModel.animatingXPGain {
                xpGainOverlay
            }
        }
        .navigationTitle("Gamification Hub")
        .navigationBarTitleDisplayMode(.large)
        .sheet(isPresented: $showingAchievements) {
            AchievementsView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingChallenges) {
            ChallengesView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingLeaderboard) {
            LeaderboardView(viewModel: viewModel)
        }
        .sheet(isPresented: $showingRewardsStore) {
            RewardsStoreView(viewModel: viewModel)
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(spacing: 16) {
            // Level badge
            HStack {
                Spacer()
                VStack(spacing: 8) {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.cyan, Color.purple],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 100, height: 100)
                            .shadow(color: .cyan.opacity(0.6), radius: 20)

                        VStack(spacing: 2) {
                            Text("LEVEL")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white.opacity(0.8))

                            Text("\(viewModel.userLevel.level)")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.white)
                        }
                    }

                    Text(viewModel.userLevel.title)
                        .font(.headline)
                        .foregroundColor(.cyan)
                        .fontWeight(.semibold)
                }
                Spacer()
            }

            // XP Progress bar
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("XP Progress")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))

                    Spacer()

                    Text("\(viewModel.userLevel.currentXP) / \(viewModel.userLevel.xpToNextLevel)")
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.cyan)
                }

                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background track
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 24)

                        // Progress fill with neon glow
                        RoundedRectangle(cornerRadius: 12)
                            .fill(
                                LinearGradient(
                                    colors: [Color.cyan, Color.purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * viewModel.userLevel.progress, height: 24)
                            .shadow(color: .cyan.opacity(0.8), radius: 10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.white.opacity(0.3), lineWidth: 1)
                            )

                        // Animated shimmer
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [Color.clear, Color.white.opacity(0.3), Color.clear],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: 50)
                            .offset(x: -50)
                            .animation(
                                Animation.linear(duration: 2)
                                    .repeatForever(autoreverses: false),
                                value: viewModel.userLevel.progress
                            )
                    }
                }
                .frame(height: 24)
            }

            // Points display with animated counter
            Button(action: {
                showingRewardsStore = true
                withAnimation(.spring()) {
                    animatePoints.toggle()
                }
            }) {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .imageScale(.large)

                    Text("\(viewModel.totalPoints)")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .contentTransition(.numericText())

                    Text("Points")
                        .font(.headline)
                        .foregroundColor(.white.opacity(0.7))

                    Spacer()

                    Image(systemName: "arrow.right.circle.fill")
                        .foregroundColor(.cyan)
                        .imageScale(.large)
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.yellow.opacity(0.6), Color.purple.opacity(0.4)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                )
                .shadow(color: .yellow.opacity(0.3), radius: 10)
                .scaleEffect(animatePoints ? 1.05 : 1.0)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                )
        )
    }

    // MARK: - Streaks Section

    private var streaksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Streaks")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.streaks, id: \.type) { streak in
                        streakCard(streak)
                    }
                }
            }
        }
    }

    private func streakCard(_ streak: StreakInfo) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(.orange)
                    .imageScale(.large)

                Text("\(streak.currentStreak)")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.white)

                Text("days")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }

            Text(streak.type)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))

            Text("Best: \(streak.longestStreak)")
                .font(.caption)
                .foregroundColor(.cyan)
        }
        .padding()
        .frame(width: 160)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.orange.opacity(0.4), lineWidth: 1)
                )
        )
    }

    // MARK: - Badge Showcase Section

    private var badgeShowcaseSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Badges")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                Button(action: { showingAchievements = true }) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundColor(.cyan)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.badges.filter { $0.isUnlocked }.prefix(6)) { badge in
                        badgeCard(badge)
                    }
                }
            }
        }
    }

    private func badgeCard(_ badge: SimpleBadge) -> some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                badge.rarity.color.opacity(0.3),
                                badge.rarity.color.opacity(0.1)
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 80, height: 80)
                    .shadow(color: badge.rarity.glowColor, radius: 15)

                Text(badge.icon)
                    .font(.system(size: 40))
            }

            Text(badge.name)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(width: 100)

            Text(badge.rarity.rawValue)
                .font(.caption2)
                .foregroundColor(badge.rarity.color)
        }
        .padding()
        .frame(width: 120)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(badge.rarity.color.opacity(0.4), lineWidth: 1)
                )
        )
    }

    // MARK: - Active Challenges Section

    private var activeChallengesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Active Challenges")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                Button(action: { showingChallenges = true }) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundColor(.cyan)
                }
            }

            VStack(spacing: 12) {
                ForEach(viewModel.challenges.filter { !$0.isCompleted }.prefix(3)) { challenge in
                    challengePreviewCard(challenge)
                }
            }
        }
    }

    private func challengePreviewCard(_ challenge: SimpleChallenge) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(challenge.type.rawValue.uppercased())
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(challenge.type.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule()
                            .fill(challenge.type.color.opacity(0.2))
                    )

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .imageScale(.small)

                    Text("\(challenge.reward)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.yellow)
                }
            }

            Text(challenge.title)
                .font(.headline)
                .foregroundColor(.white)

            Text(challenge.description)
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.white.opacity(0.1))
                        .frame(height: 8)

                    RoundedRectangle(cornerRadius: 8)
                        .fill(challenge.type.color)
                        .frame(width: geometry.size.width * challenge.progress, height: 8)
                        .shadow(color: challenge.type.color.opacity(0.6), radius: 5)
                }
            }
            .frame(height: 8)

            HStack {
                Text("\(challenge.current) / \(challenge.target)")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))

                Spacer()

                Text("Expires \(timeUntil(challenge.expiresAt))")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(challenge.type.color.opacity(0.3), lineWidth: 1)
                )
        )
    }

    // MARK: - Leaderboard Preview Section

    private var leaderboardPreviewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Leaderboard")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                Button(action: { showingLeaderboard = true }) {
                    Text("Full Rankings")
                        .font(.subheadline)
                        .foregroundColor(.cyan)
                }
            }

            VStack(spacing: 8) {
                ForEach(viewModel.friendsLeaderboard.prefix(5)) { entry in
                    leaderboardRow(entry)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                )
        )
    }

    private func leaderboardRow(_ entry: SimpleLeaderboardEntry) -> some View {
        HStack(spacing: 12) {
            // Rank badge
            Text("\(entry.rank)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(entry.isCurrentUser ? .cyan : .white.opacity(0.7))
                .frame(width: 30)

            // Avatar
            Text(entry.avatar)
                .font(.system(size: 24))

            // Username
            Text(entry.username)
                .font(.subheadline)
                .fontWeight(entry.isCurrentUser ? .bold : .regular)
                .foregroundColor(.white)

            Spacer()

            // Points
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .imageScale(.small)

                Text("\(entry.points)")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(entry.isCurrentUser ? Color.cyan.opacity(0.2) : Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            entry.isCurrentUser ? Color.cyan.opacity(0.6) : Color.clear,
                            lineWidth: 2
                        )
                )
        )
        .shadow(color: entry.isCurrentUser ? Color.cyan.opacity(0.3) : Color.clear, radius: 10)
    }

    // MARK: - XP Gain Overlay

    private var xpGainOverlay: some View {
        VStack {
            Spacer()

            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .imageScale(.large)

                Text("+\(viewModel.xpGainAmount) XP")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding()
            .background(
                Capsule()
                    .fill(Color.black.opacity(0.8))
                    .overlay(
                        Capsule()
                            .stroke(Color.yellow, lineWidth: 2)
                    )
            )
            .shadow(color: .yellow.opacity(0.6), radius: 20)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .padding(.bottom, 100)
        }
        .animation(.spring(), value: viewModel.animatingXPGain)
    }

    // MARK: - Helper Functions

    private func timeUntil(_ date: Date) -> String {
        let components = Calendar.current.dateComponents([.hour, .minute], from: Date(), to: date)

        if let hours = components.hour, hours > 0 {
            return "in \(hours)h"
        } else if let minutes = components.minute {
            return "in \(minutes)m"
        }
        return "soon"
    }
}

// MARK: - Floating Particle Modifier

struct FloatingParticle: ViewModifier {
    let duration: Double
    @State private var offset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .offset(y: offset)
            .onAppear {
                withAnimation(
                    Animation.linear(duration: duration)
                        .repeatForever(autoreverses: true)
                ) {
                    offset = -50
                }
            }
    }
}

#Preview {
    NavigationView {
        GamificationView()
    }
}
