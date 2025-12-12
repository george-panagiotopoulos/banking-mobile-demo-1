//
//  ChallengesView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct ChallengesView: View {
    @ObservedObject var viewModel: GamificationViewModel
    @State private var selectedType: SimpleChallengeType = .daily
    @Environment(\.dismiss) private var dismiss
    @State private var completedChallengeId: String?
    @State private var showingCompletionAnimation = false

    var body: some View {
        NavigationView {
            ZStack {
                // Sci-fi gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.05, blue: 0.15),
                        Color(red: 0.1, green: 0.05, blue: 0.2),
                        Color(red: 0.15, green: 0.05, blue: 0.15)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Challenge type selector
                    challengeTypeSelector

                    // Challenges list
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(filteredChallenges) { challenge in
                                challengeCard(challenge)
                            }
                        }
                        .padding()
                    }
                }

                // Completion animation overlay
                if showingCompletionAnimation {
                    completionOverlay
                }
            }
            .navigationTitle("Challenges")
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

    // MARK: - Challenge Type Selector

    private var challengeTypeSelector: some View {
        HStack(spacing: 16) {
            ForEach([SimpleChallengeType.daily, .weekly, .monthly], id: \.self) { type in
                typeButton(type)
            }
        }
        .padding()
        .background(Color.black.opacity(0.3))
    }

    private func typeButton(_ type: SimpleChallengeType) -> some View {
        Button(action: {
            withAnimation(.spring()) {
                selectedType = type
            }
        }) {
            VStack(spacing: 4) {
                Text(type.rawValue)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundColor(selectedType == type ? type.color : .white.opacity(0.6))

                Text("\(challengeCount(for: type))")
                    .font(.caption2)
                    .foregroundColor(selectedType == type ? type.color : .white.opacity(0.5))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selectedType == type ? type.color.opacity(0.2) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(
                                selectedType == type ? type.color : Color.white.opacity(0.2),
                                lineWidth: 2
                            )
                    )
            )
        }
    }

    // MARK: - Challenge Card

    private func challengeCard(_ challenge: SimpleChallenge) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.title)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text(challenge.description)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer()

                // Reward badge
                VStack(spacing: 2) {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                        .imageScale(.medium)

                    Text("\(challenge.reward)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.yellow)

                    Text("XP")
                        .font(.caption2)
                        .foregroundColor(.yellow.opacity(0.7))
                }
                .padding(8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.yellow.opacity(0.1))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                        )
                )
            }

            // Progress section
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Progress")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))

                    Spacer()

                    Text("\(challenge.current) / \(challenge.target)")
                        .font(.caption)
                        .fontWeight(.semibold)
                        .foregroundColor(challenge.type.color)
                }

                // Progress bar with holographic effect
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        // Background track
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 20)

                        // Progress fill
                        RoundedRectangle(cornerRadius: 10)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        challenge.type.color,
                                        challenge.type.color.opacity(0.7)
                                    ],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geometry.size.width * challenge.progress, height: 20)
                            .shadow(color: challenge.type.color.opacity(0.6), radius: 10)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10)
                                    .stroke(challenge.type.color.opacity(0.5), lineWidth: 1)
                            )

                        // Animated shimmer
                        if !challenge.isCompleted {
                            Rectangle()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.clear,
                                            Color.white.opacity(0.4),
                                            Color.clear
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: 30)
                                .offset(x: -30)
                                .mask(
                                    RoundedRectangle(cornerRadius: 10)
                                        .frame(width: geometry.size.width * challenge.progress, height: 20)
                                )
                                .animation(
                                    Animation.linear(duration: 1.5)
                                        .repeatForever(autoreverses: false),
                                    value: challenge.progress
                                )
                        }

                        // Percentage text
                        Text("\(Int(challenge.progress * 100))%")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(height: 20)
            }

            // Footer
            HStack {
                // Expiration time
                HStack(spacing: 4) {
                    Image(systemName: "clock.fill")
                        .foregroundColor(challenge.type.color)
                        .imageScale(.small)

                    Text("Expires \(timeUntil(challenge.expiresAt))")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.7))
                }

                Spacer()

                // Action button
                if challenge.isCompleted {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)

                        Text("Completed")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.green)
                    }
                } else if challenge.progress >= 1.0 {
                    Button(action: {
                        claimReward(challenge)
                    }) {
                        HStack(spacing: 4) {
                            Image(systemName: "gift.fill")
                                .foregroundColor(.white)

                            Text("Claim Reward")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [challenge.type.color, challenge.type.color.opacity(0.7)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                        .shadow(color: challenge.type.color.opacity(0.6), radius: 10)
                    }
                } else {
                    Text("\(Int((1.0 - challenge.progress) * Double(challenge.target))) to go")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    challenge.type.color.opacity(0.6),
                                    challenge.type.color.opacity(0.2)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: challenge.type.color.opacity(0.2), radius: 10)
    }

    // MARK: - Completion Overlay

    private var completionOverlay: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Animated checkmark
                ZStack {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.green.opacity(0.6), Color.green.opacity(0.2), .clear],
                                center: .center,
                                startRadius: 0,
                                endRadius: 80
                            )
                        )
                        .frame(width: 160, height: 160)

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                        .shadow(color: .green.opacity(0.8), radius: 20)
                }
                .scaleEffect(showingCompletionAnimation ? 1.0 : 0.5)
                .opacity(showingCompletionAnimation ? 1.0 : 0.0)

                VStack(spacing: 8) {
                    Text("Challenge Complete!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    if let challenge = viewModel.challenges.first(where: { $0.id == completedChallengeId }) {
                        HStack(spacing: 4) {
                            Image(systemName: "star.fill")
                                .foregroundColor(.yellow)

                            Text("+\(challenge.reward) XP")
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.yellow)
                        }
                    }
                }
            }
        }
        .transition(.opacity)
        .animation(.spring(), value: showingCompletionAnimation)
    }

    // MARK: - Helper Functions

    private var filteredChallenges: [SimpleChallenge] {
        viewModel.getChallengesByType(selectedType)
    }

    private func challengeCount(for type: SimpleChallengeType) -> Int {
        viewModel.getChallengesByType(type).filter { !$0.isCompleted }.count
    }

    private func timeUntil(_ date: Date) -> String {
        let components = Calendar.current.dateComponents([.day, .hour, .minute], from: Date(), to: date)

        if let days = components.day, days > 0 {
            return "in \(days)d \(components.hour ?? 0)h"
        } else if let hours = components.hour, hours > 0 {
            return "in \(hours)h \(components.minute ?? 0)m"
        } else if let minutes = components.minute {
            return "in \(minutes)m"
        }
        return "soon"
    }

    private func claimReward(_ challenge: SimpleChallenge) {
        completedChallengeId = challenge.id
        withAnimation(.spring()) {
            showingCompletionAnimation = true
        }

        viewModel.completeChallenge(challenge)

        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            withAnimation(.spring()) {
                showingCompletionAnimation = false
            }
        }
    }
}

#Preview {
    ChallengesView(viewModel: GamificationViewModel())
}
