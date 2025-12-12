//
//  LeaderboardView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct LeaderboardView: View {
    @ObservedObject var viewModel: GamificationViewModel
    @State private var selectedScope: LeaderboardScope = .friends
    @State private var selectedPeriod: LeaderboardPeriod = .weekly
    @Environment(\.dismiss) private var dismiss

    enum LeaderboardScope: String, CaseIterable {
        case friends = "Friends"
        case regional = "Regional"
        case global = "Global"
    }

    enum LeaderboardPeriod: String, CaseIterable {
        case weekly = "Week"
        case monthly = "Month"
        case allTime = "All Time"
    }

    var body: some View {
        NavigationView {
            ZStack {
                // Sci-fi gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.05, blue: 0.15),
                        Color(red: 0.1, green: 0.05, blue: 0.2)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Scope selector
                    scopeSelector

                    // Period selector
                    periodSelector

                    // Leaderboard content
                    ScrollView {
                        VStack(spacing: 16) {
                            // Top 3 podium
                            if currentLeaderboard.count >= 3 {
                                podiumView
                                    .padding(.vertical)
                            }

                            // Rest of leaderboard
                            VStack(spacing: 8) {
                                ForEach(currentLeaderboard.dropFirst(min(3, currentLeaderboard.count))) { entry in
                                    leaderboardRow(entry)
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.bottom, 100)
                    }

                    // Current user rank footer
                    if let userEntry = currentLeaderboard.first(where: { $0.isCurrentUser }) {
                        userRankFooter(userEntry)
                    }
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.7))
                            .imageScale(.large)
                    }
                }
            }
        }
    }

    // MARK: - Scope Selector

    private var scopeSelector: some View {
        HStack(spacing: 0) {
            ForEach(LeaderboardScope.allCases, id: \.self) { scope in
                Button(action: {
                    withAnimation(.spring()) {
                        selectedScope = scope
                    }
                }) {
                    Text(scope.rawValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(selectedScope == scope ? .white : .white.opacity(0.6))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            selectedScope == scope
                                ? Color.cyan.opacity(0.3)
                                : Color.clear
                        )
                }
            }
        }
        .background(Color.black.opacity(0.3))
    }

    // MARK: - Period Selector

    private var periodSelector: some View {
        HStack(spacing: 12) {
            ForEach(LeaderboardPeriod.allCases, id: \.self) { period in
                Button(action: {
                    withAnimation(.spring()) {
                        selectedPeriod = period
                    }
                }) {
                    Text(period.rawValue)
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(selectedPeriod == period ? .black : .white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(selectedPeriod == period ? Color.cyan : Color.white.opacity(0.1))
                        )
                }
            }
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity)
        .background(Color.black.opacity(0.2))
    }

    // MARK: - Podium View

    private var podiumView: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // 2nd place
            if currentLeaderboard.count >= 2 {
                podiumCard(currentLeaderboard[1], height: 140, color: .gray)
            }

            // 1st place
            if currentLeaderboard.count >= 1 {
                podiumCard(currentLeaderboard[0], height: 180, color: .yellow)
            }

            // 3rd place
            if currentLeaderboard.count >= 3 {
                podiumCard(currentLeaderboard[2], height: 120, color: .orange)
            }
        }
        .padding(.horizontal)
    }

    private func podiumCard(_ entry: SimpleLeaderboardEntry, height: CGFloat, color: Color) -> some View {
        VStack(spacing: 8) {
            // Crown for 1st place
            if entry.rank == 1 {
                Image(systemName: "crown.fill")
                    .foregroundColor(.yellow)
                    .font(.title2)
                    .shadow(color: .yellow.opacity(0.8), radius: 10)
            }

            // Avatar with glow
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [color.opacity(0.4), color.opacity(0.1), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 80, height: 80)

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.3), color.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .overlay(
                        Circle()
                            .stroke(color, lineWidth: 2)
                    )

                Text(entry.avatar)
                    .font(.system(size: 30))
            }

            // Username
            Text(entry.username)
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .lineLimit(1)

            // Level badge
            Text("Lvl \(entry.level)")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.7))
                .padding(.horizontal, 8)
                .padding(.vertical, 2)
                .background(
                    Capsule()
                        .fill(Color.white.opacity(0.1))
                )

            // Points
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .foregroundColor(color)
                    .imageScale(.small)

                Text("\(entry.points)")
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }

            Spacer()

            // Rank badge
            Text("\(entry.rank)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(color.opacity(0.2))
                )
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.5), lineWidth: entry.rank == 1 ? 2 : 1)
                )
        )
        .shadow(color: entry.rank == 1 ? color.opacity(0.4) : .clear, radius: 15)
    }

    // MARK: - Leaderboard Row

    private func leaderboardRow(_ entry: SimpleLeaderboardEntry) -> some View {
        HStack(spacing: 16) {
            // Rank with animated position
            Text("\(entry.rank)")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(entry.isCurrentUser ? .cyan : .white.opacity(0.7))
                .frame(width: 40)
                .contentTransition(.numericText())

            // Avatar
            ZStack {
                if entry.isCurrentUser {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.cyan.opacity(0.4), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 30
                            )
                        )
                        .frame(width: 60, height: 60)
                }

                Circle()
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Circle()
                            .stroke(
                                entry.isCurrentUser ? Color.cyan : Color.white.opacity(0.2),
                                lineWidth: 2
                            )
                    )

                Text(entry.avatar)
                    .font(.system(size: 24))
            }

            // User info
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.username)
                    .font(.subheadline)
                    .fontWeight(entry.isCurrentUser ? .bold : .regular)
                    .foregroundColor(.white)

                Text("Level \(entry.level)")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }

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
                    .contentTransition(.numericText())
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(entry.isCurrentUser ? Color.cyan.opacity(0.15) : Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            entry.isCurrentUser ? Color.cyan.opacity(0.6) : Color.clear,
                            lineWidth: 2
                        )
                )
        )
        .shadow(color: entry.isCurrentUser ? Color.cyan.opacity(0.3) : .clear, radius: 10)
        .scaleEffect(entry.isCurrentUser ? 1.02 : 1.0)
    }

    // MARK: - User Rank Footer

    private func userRankFooter(_ entry: SimpleLeaderboardEntry) -> some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.cyan.opacity(0.5))

            HStack(spacing: 16) {
                // Rank indicator with glow
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.cyan.opacity(0.6), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 30
                            )
                        )
                        .frame(width: 60, height: 60)

                    VStack(spacing: 2) {
                        Text("\(entry.rank)")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundColor(.cyan)

                        Text("Rank")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Your Position")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .imageScale(.small)

                        Text("\(entry.points) points")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }
                }

                Spacer()

                // Points to next rank
                if entry.rank > 1, let nextEntry = currentLeaderboard.first(where: { $0.rank == entry.rank - 1 }) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("\(nextEntry.points - entry.points)")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundColor(.cyan)

                        Text("to next rank")
                            .font(.caption2)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
            }
            .padding()
            .background(
                Color.black.opacity(0.6)
                    .blur(radius: 20)
            )
        }
    }

    // MARK: - Computed Properties

    private var currentLeaderboard: [SimpleLeaderboardEntry] {
        switch selectedScope {
        case .friends:
            return viewModel.friendsLeaderboard
        case .regional, .global:
            return viewModel.leaderboard
        }
    }
}

#Preview {
    LeaderboardView(viewModel: GamificationViewModel())
}
