//
//  AchievementsView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct AchievementsView: View {
    @ObservedObject var viewModel: GamificationViewModel
    @State private var selectedCategory: SimpleBadgeCategory = .saving
    @State private var selectedBadge: SimpleBadge?
    @State private var showingBadgeDetail = false
    @Environment(\.dismiss) private var dismiss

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
                    // Category selector
                    categorySelector

                    // Badges grid
                    ScrollView {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 20
                        ) {
                            ForEach(filteredBadges) { badge in
                                badgeCell(badge)
                                    .onTapGesture {
                                        selectedBadge = badge
                                        showingBadgeDetail = true
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Achievements")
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
            .sheet(isPresented: $showingBadgeDetail) {
                if let badge = selectedBadge {
                    BadgeDetailView(badge: badge)
                }
            }
        }
    }

    // MARK: - Category Selector

    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(SimpleBadgeCategory.allCases, id: \.self) { category in
                    categoryButton(category)
                }
            }
            .padding()
        }
        .background(Color.black.opacity(0.3))
    }

    private func categoryButton(_ category: SimpleBadgeCategory) -> some View {
        Button(action: {
            withAnimation(.spring()) {
                selectedCategory = category
            }
        }) {
            Text(category.rawValue)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(selectedCategory == category ? .black : .white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(selectedCategory == category ? category.color : Color.white.opacity(0.1))
                        .shadow(
                            color: selectedCategory == category ? category.color.opacity(0.6) : .clear,
                            radius: 10
                        )
                )
        }
    }

    // MARK: - Badge Cell

    private func badgeCell(_ badge: SimpleBadge) -> some View {
        VStack(spacing: 8) {
            ZStack {
                // Glow effect
                if badge.isUnlocked {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    badge.rarity.glowColor,
                                    badge.rarity.glowColor.opacity(0.3),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 50
                            )
                        )
                        .frame(width: 100, height: 100)
                        .blur(radius: 10)
                }

                // Badge circle
                Circle()
                    .fill(
                        badge.isUnlocked
                            ? LinearGradient(
                                colors: [
                                    badge.rarity.color.opacity(0.3),
                                    badge.rarity.color.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            : LinearGradient(
                                colors: [Color.white.opacity(0.05), Color.white.opacity(0.02)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                    )
                    .frame(width: 80, height: 80)
                    .overlay(
                        Circle()
                            .stroke(
                                badge.isUnlocked ? badge.rarity.color.opacity(0.6) : Color.white.opacity(0.2),
                                lineWidth: 2
                            )
                    )

                // Icon
                if badge.isUnlocked {
                    Text(badge.icon)
                        .font(.system(size: 40))
                } else {
                    Image(systemName: "lock.fill")
                        .font(.system(size: 30))
                        .foregroundColor(.white.opacity(0.3))
                }

                // Progress ring for locked badges
                if !badge.isUnlocked && badge.progress > 0 {
                    Circle()
                        .trim(from: 0, to: badge.progress)
                        .stroke(
                            badge.category.color,
                            style: StrokeStyle(lineWidth: 3, lineCap: .round)
                        )
                        .frame(width: 88, height: 88)
                        .rotationEffect(.degrees(-90))
                }
            }

            // Badge name
            Text(badge.name)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(badge.isUnlocked ? .white : .white.opacity(0.5))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .frame(height: 32)

            // Rarity indicator
            if badge.isUnlocked {
                Text(badge.rarity.rawValue)
                    .font(.caption2)
                    .foregroundColor(badge.rarity.color)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(badge.rarity.color.opacity(0.2))
                    )
            } else {
                Text("\(Int(badge.progress * 100))%")
                    .font(.caption2)
                    .foregroundColor(.white.opacity(0.5))
            }
        }
        .frame(width: 110, height: 160)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
        )
        .scaleEffect(badge.isUnlocked ? 1.0 : 0.95)
        .opacity(badge.isUnlocked ? 1.0 : 0.6)
    }

    // MARK: - Computed Properties

    private var filteredBadges: [SimpleBadge] {
        viewModel.getBadgesByCategory(selectedCategory)
    }
}

// MARK: - Badge Detail View

struct BadgeDetailView: View {
    let badge: SimpleBadge
    @Environment(\.dismiss) private var dismiss
    @State private var showConfetti = false

    var body: some View {
        ZStack {
            // Background
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.05, blue: 0.2)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            // Confetti for unlocked badges
            if showConfetti && badge.isUnlocked {
                ForEach(0..<50, id: \.self) { _ in
                    ConfettiParticle()
                }
            }

            VStack(spacing: 24) {
                // Close button
                HStack {
                    Spacer()
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.white.opacity(0.7))
                            .imageScale(.large)
                    }
                }
                .padding()

                Spacer()

                // Large badge display
                ZStack {
                    // Animated glow
                    if badge.isUnlocked {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [
                                        badge.rarity.glowColor,
                                        badge.rarity.glowColor.opacity(0.3),
                                        .clear
                                    ],
                                    center: .center,
                                    startRadius: 0,
                                    endRadius: 100
                                )
                            )
                            .frame(width: 200, height: 200)
                            .blur(radius: 20)
                            .scaleEffect(showConfetti ? 1.2 : 1.0)
                            .animation(
                                Animation.easeInOut(duration: 1.5)
                                    .repeatForever(autoreverses: true),
                                value: showConfetti
                            )
                    }

                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    badge.rarity.color.opacity(0.3),
                                    badge.rarity.color.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 160, height: 160)
                        .overlay(
                            Circle()
                                .stroke(badge.rarity.color, lineWidth: 3)
                        )

                    if badge.isUnlocked {
                        Text(badge.icon)
                            .font(.system(size: 80))
                    } else {
                        Image(systemName: "lock.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.white.opacity(0.3))
                    }
                }

                // Badge info
                VStack(spacing: 12) {
                    Text(badge.name)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text(badge.rarity.rawValue.uppercased())
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(badge.rarity.color)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(badge.rarity.color.opacity(0.2))
                        )

                    Text(badge.description)
                        .font(.body)
                        .foregroundColor(.white.opacity(0.8))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    if badge.isUnlocked, let date = badge.unlockedDate {
                        Text("Unlocked on \(formattedDate(date))")
                            .font(.caption)
                            .foregroundColor(.cyan)
                            .padding(.top, 8)
                    }
                }

                // Requirement
                VStack(alignment: .leading, spacing: 8) {
                    Text("Requirement")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(.white.opacity(0.7))

                    Text(badge.requirement)
                        .font(.subheadline)
                        .foregroundColor(.white)

                    if !badge.isUnlocked {
                        // Progress bar
                        GeometryReader { geometry in
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.white.opacity(0.1))
                                    .frame(height: 8)

                                RoundedRectangle(cornerRadius: 8)
                                    .fill(badge.category.color)
                                    .frame(width: geometry.size.width * badge.progress, height: 8)
                                    .shadow(color: badge.category.color.opacity(0.6), radius: 5)
                            }
                        }
                        .frame(height: 8)

                        Text("\(Int(badge.progress * 100))% Complete")
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.white.opacity(0.05))
                )
                .padding(.horizontal)

                Spacer()
            }
        }
        .onAppear {
            if badge.isUnlocked {
                showConfetti = true
            }
        }
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

// MARK: - Confetti Particle

struct ConfettiParticle: View {
    @State private var animate = false
    let colors: [Color] = [.cyan, .purple, .pink, .yellow, .green]
    let randomColor: Color
    let randomX: CGFloat
    let randomDelay: Double

    init() {
        randomColor = colors.randomElement() ?? .cyan
        randomX = CGFloat.random(in: -200...200)
        randomDelay = Double.random(in: 0...2)
    }

    var body: some View {
        Circle()
            .fill(randomColor)
            .frame(width: 8, height: 8)
            .offset(x: animate ? randomX : 0, y: animate ? 1000 : -100)
            .opacity(animate ? 0 : 1)
            .onAppear {
                withAnimation(
                    Animation.linear(duration: 3)
                        .delay(randomDelay)
                ) {
                    animate = true
                }
            }
    }
}

#Preview {
    AchievementsView(viewModel: GamificationViewModel())
}
