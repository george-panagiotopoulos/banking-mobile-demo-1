//
//  RewardsStoreView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct RewardsStoreView: View {
    @ObservedObject var viewModel: GamificationViewModel
    @State private var selectedCategory: SimpleRewardCategory = .cashback
    @State private var selectedReward: RewardItem?
    @State private var showingRedemptionConfirm = false
    @State private var showingRedemptionSuccess = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                // Sci-fi gradient background
                LinearGradient(
                    colors: [
                        Color(red: 0.05, green: 0.05, blue: 0.15),
                        Color(red: 0.1, green: 0.05, blue: 0.2),
                        Color(red: 0.15, green: 0.1, blue: 0.15)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Points balance header
                    pointsBalanceHeader

                    // Category selector
                    categorySelector

                    // Rewards grid
                    ScrollView {
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible()),
                                GridItem(.flexible())
                            ],
                            spacing: 16
                        ) {
                            ForEach(filteredRewards) { reward in
                                rewardCard(reward)
                                    .onTapGesture {
                                        selectedReward = reward
                                        showingRedemptionConfirm = true
                                    }
                            }
                        }
                        .padding()
                    }
                }

                // Redemption success overlay
                if showingRedemptionSuccess {
                    redemptionSuccessOverlay
                }
            }
            .navigationTitle("Rewards Store")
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
            .alert("Redeem Reward", isPresented: $showingRedemptionConfirm) {
                Button("Cancel", role: .cancel) { }
                Button("Redeem") {
                    redeemSelectedReward()
                }
            } message: {
                if let reward = selectedReward {
                    Text("Redeem '\(reward.name)' for \(reward.cost) points?")
                }
            }
        }
    }

    // MARK: - Points Balance Header

    private var pointsBalanceHeader: some View {
        VStack(spacing: 12) {
            Text("Your Points")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))

            HStack(spacing: 8) {
                Image(systemName: "star.fill")
                    .foregroundColor(.yellow)
                    .font(.title2)

                Text("\(viewModel.totalPoints)")
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(.white)
                    .contentTransition(.numericText())
            }

            Text("Available for redemption")
                .font(.caption)
                .foregroundColor(.cyan)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.yellow.opacity(0.1),
                            Color.purple.opacity(0.1)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: [Color.yellow.opacity(0.4), Color.purple.opacity(0.4)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: .yellow.opacity(0.2), radius: 15)
        .padding()
    }

    // MARK: - Category Selector

    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(SimpleRewardCategory.allCases, id: \.self) { category in
                    categoryButton(category)
                }
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 12)
        .background(Color.black.opacity(0.3))
    }

    private func categoryButton(_ category: SimpleRewardCategory) -> some View {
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

    // MARK: - Reward Card

    private func rewardCard(_ reward: RewardItem) -> some View {
        let canAfford = viewModel.totalPoints >= reward.cost

        return VStack(alignment: .leading, spacing: 12) {
            // Icon with glow
            ZStack {
                if canAfford {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    reward.category.color.opacity(0.4),
                                    reward.category.color.opacity(0.1),
                                    .clear
                                ],
                                center: .center,
                                startRadius: 0,
                                endRadius: 40
                            )
                        )
                        .frame(width: 80, height: 80)
                }

                Text(reward.icon)
                    .font(.system(size: 48))
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 8)

            VStack(alignment: .leading, spacing: 6) {
                Text(reward.name)
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .lineLimit(2)
                    .frame(height: 44)

                Text(reward.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
                    .lineLimit(3)
                    .frame(height: 39)

                // Availability
                HStack(spacing: 4) {
                    Image(systemName: reward.availability.contains("Limited") ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                        .foregroundColor(reward.availability.contains("Limited") ? .orange : .green)
                        .imageScale(.small)

                    Text(reward.availability)
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.6))
                }
                .padding(.top, 4)
            }

            Spacer()

            // Cost and redeem button
            VStack(spacing: 8) {
                Divider()
                    .background(Color.white.opacity(0.2))

                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                            .imageScale(.small)

                        Text("\(reward.cost)")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }

                    Spacer()

                    if canAfford {
                        Text("Redeem")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(reward.category.color)
                            )
                    } else {
                        Text("Locked")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.white.opacity(0.5))
                    }
                }
            }
        }
        .padding()
        .frame(height: 300)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(canAfford ? 0.08 : 0.03))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            canAfford ? reward.category.color.opacity(0.6) : Color.white.opacity(0.1),
                            lineWidth: 1
                        )
                )
        )
        .shadow(color: canAfford ? reward.category.color.opacity(0.3) : .clear, radius: 10)
        .opacity(canAfford ? 1.0 : 0.7)
        .overlay(
            !canAfford ? lockOverlay : nil
        )
    }

    private var lockOverlay: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.black.opacity(0.5))

            VStack(spacing: 8) {
                Image(systemName: "lock.fill")
                    .font(.title2)
                    .foregroundColor(.white.opacity(0.7))

                Text("Not enough points")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.7))
            }
        }
    }

    // MARK: - Redemption Success Overlay

    private var redemptionSuccessOverlay: some View {
        ZStack {
            Color.black.opacity(0.8)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                // Animated success icon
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
                        .scaleEffect(showingRedemptionSuccess ? 1.0 : 0.5)

                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.green)
                        .shadow(color: .green.opacity(0.8), radius: 20)
                }

                VStack(spacing: 12) {
                    Text("Reward Redeemed!")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    if let reward = selectedReward {
                        VStack(spacing: 8) {
                            Text(reward.icon)
                                .font(.system(size: 40))

                            Text(reward.name)
                                .font(.headline)
                                .foregroundColor(.white)

                            Text("Check your email for redemption details")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.7))
                                .multilineTextAlignment(.center)
                                .padding(.horizontal)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.1))
                        )
                    }
                }

                Button(action: {
                    withAnimation(.spring()) {
                        showingRedemptionSuccess = false
                    }
                }) {
                    Text("Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            Capsule()
                                .fill(Color.cyan)
                        )
                        .padding(.horizontal, 40)
                }
            }
        }
        .transition(.opacity)
    }

    // MARK: - Helper Functions

    private var filteredRewards: [RewardItem] {
        viewModel.rewardItems.filter { $0.category == selectedCategory }
    }

    private func redeemSelectedReward() {
        guard let reward = selectedReward else { return }

        if viewModel.totalPoints >= reward.cost {
            viewModel.redeemReward(reward)

            withAnimation(.spring()) {
                showingRedemptionSuccess = true
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                withAnimation(.spring()) {
                    showingRedemptionSuccess = false
                }
            }
        }
    }
}

#Preview {
    RewardsStoreView(viewModel: GamificationViewModel())
}
