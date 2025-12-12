//
//  GamificationViewModel.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import Foundation
import SwiftUI

// MARK: - Models

struct UserLevel {
    let level: Int
    let currentXP: Int
    let xpToNextLevel: Int
    let title: String

    var progress: Double {
        Double(currentXP) / Double(xpToNextLevel)
    }
}

struct SimpleBadge: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let category: SimpleBadgeCategory
    let rarity: SimpleBadgeRarity
    let icon: String
    let isUnlocked: Bool
    let unlockedDate: Date?
    let progress: Double
    let requirement: String
}

enum SimpleBadgeCategory: String, CaseIterable {
    case saving = "Saving"
    case spending = "Spending"
    case investment = "Investment"
    case social = "Social"
    case milestones = "Milestones"

    var color: Color {
        switch self {
        case .saving: return .cyan
        case .spending: return .purple
        case .investment: return .green
        case .social: return .pink
        case .milestones: return .yellow
        }
    }
}

enum SimpleBadgeRarity: String {
    case common = "Common"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"

    var color: Color {
        switch self {
        case .common: return .gray
        case .rare: return .blue
        case .epic: return .purple
        case .legendary: return .yellow
        }
    }

    var glowColor: Color {
        switch self {
        case .common: return .white.opacity(0.3)
        case .rare: return .blue.opacity(0.5)
        case .epic: return .purple.opacity(0.6)
        case .legendary: return .yellow.opacity(0.8)
        }
    }
}

struct SimpleChallenge: Identifiable, Hashable {
    let id: String
    let title: String
    let description: String
    let type: SimpleChallengeType
    let progress: Double
    let target: Int
    let current: Int
    let reward: Int
    let expiresAt: Date
    let isCompleted: Bool
}

enum SimpleChallengeType: String {
    case daily = "Daily"
    case weekly = "Weekly"
    case monthly = "Monthly"

    var color: Color {
        switch self {
        case .daily: return .cyan
        case .weekly: return .purple
        case .monthly: return .yellow
        }
    }
}

struct SimpleLeaderboardEntry: Identifiable, Hashable {
    let id: String
    let rank: Int
    let username: String
    let avatar: String
    let points: Int
    let level: Int
    let isCurrentUser: Bool
}

struct StreakInfo {
    let currentStreak: Int
    let longestStreak: Int
    let type: String
}

struct RewardItem: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let cost: Int
    let category: SimpleRewardCategory
    let icon: String
    let availability: String
}

enum SimpleRewardCategory: String, CaseIterable {
    case cashback = "Cashback"
    case feeWaivers = "Fee Waivers"
    case premiumFeatures = "Premium Features"
    case partnerRewards = "Partner Rewards"

    var color: Color {
        switch self {
        case .cashback: return .green
        case .feeWaivers: return .cyan
        case .premiumFeatures: return .purple
        case .partnerRewards: return .pink
        }
    }
}

// MARK: - ViewModel

class GamificationViewModel: ObservableObject {
    @Published var userLevel: UserLevel
    @Published var totalPoints: Int
    @Published var badges: [SimpleBadge]
    @Published var challenges: [SimpleChallenge]
    @Published var leaderboard: [SimpleLeaderboardEntry]
    @Published var friendsLeaderboard: [SimpleLeaderboardEntry]
    @Published var streaks: [StreakInfo]
    @Published var recentlyUnlockedBadge: SimpleBadge?
    @Published var rewardItems: [RewardItem]
    @Published var animatingXPGain: Bool = false
    @Published var xpGainAmount: Int = 0

    init() {
        // Initialize with stub data
        self.userLevel = UserLevel(
            level: 15,
            currentXP: 2450,
            xpToNextLevel: 3000,
            title: "Cyber Banker"
        )

        self.totalPoints = 15750

        self.badges = [
            // Saving badges
            SimpleBadge(
                id: "first-save",
                name: "First Save",
                description: "Made your first savings deposit",
                category: .saving,
                rarity: .common,
                icon: "🎯",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*45),
                progress: 1.0,
                requirement: "Complete 1 savings deposit"
            ),
            SimpleBadge(
                id: "saving-streak-7",
                name: "Week Warrior",
                description: "Saved money for 7 consecutive days",
                category: .saving,
                rarity: .rare,
                icon: "⚡",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*30),
                progress: 1.0,
                requirement: "Save for 7 days in a row"
            ),
            SimpleBadge(
                id: "save-1000",
                name: "Kilobyte Saver",
                description: "Accumulated $1,000 in savings",
                category: .saving,
                rarity: .epic,
                icon: "💎",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*20),
                progress: 1.0,
                requirement: "Reach $1,000 in savings"
            ),
            SimpleBadge(
                id: "save-10000",
                name: "Megabyte Master",
                description: "Accumulated $10,000 in savings",
                category: .saving,
                rarity: .legendary,
                icon: "👑",
                isUnlocked: false,
                unlockedDate: nil,
                progress: 0.68,
                requirement: "Reach $10,000 in savings"
            ),

            // Spending badges
            SimpleBadge(
                id: "smart-shopper",
                name: "Smart Shopper",
                description: "Used budgeting insights 10 times",
                category: .spending,
                rarity: .common,
                icon: "🛍️",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*35),
                progress: 1.0,
                requirement: "Check budget insights 10 times"
            ),
            SimpleBadge(
                id: "contactless-pro",
                name: "Contactless Pro",
                description: "Made 50 contactless payments",
                category: .spending,
                rarity: .rare,
                icon: "📱",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*15),
                progress: 1.0,
                requirement: "Make 50 contactless payments"
            ),
            SimpleBadge(
                id: "budget-master",
                name: "Budget Master",
                description: "Stayed within budget for 3 months",
                category: .spending,
                rarity: .epic,
                icon: "📊",
                isUnlocked: false,
                unlockedDate: nil,
                progress: 0.67,
                requirement: "Stay within budget for 3 consecutive months"
            ),

            // Investment badges
            SimpleBadge(
                id: "first-investment",
                name: "Market Rookie",
                description: "Made your first investment",
                category: .investment,
                rarity: .common,
                icon: "📈",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*40),
                progress: 1.0,
                requirement: "Complete first investment"
            ),
            SimpleBadge(
                id: "diversified",
                name: "Diversification Guru",
                description: "Invested in 5 different assets",
                category: .investment,
                rarity: .rare,
                icon: "🌐",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*25),
                progress: 1.0,
                requirement: "Hold 5 different investments"
            ),
            SimpleBadge(
                id: "profit-10-percent",
                name: "Profit Prophet",
                description: "Achieved 10% portfolio growth",
                category: .investment,
                rarity: .epic,
                icon: "🚀",
                isUnlocked: false,
                unlockedDate: nil,
                progress: 0.82,
                requirement: "Grow portfolio by 10%"
            ),
            SimpleBadge(
                id: "diamond-hands",
                name: "Diamond Hands",
                description: "Held investment for 1 year",
                category: .investment,
                rarity: .legendary,
                icon: "💠",
                isUnlocked: false,
                unlockedDate: nil,
                progress: 0.45,
                requirement: "Hold any investment for 365 days"
            ),

            // Social badges
            SimpleBadge(
                id: "friend-referral",
                name: "Network Builder",
                description: "Referred 5 friends to NexusBank",
                category: .social,
                rarity: .rare,
                icon: "👥",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*18),
                progress: 1.0,
                requirement: "Refer 5 friends"
            ),
            SimpleBadge(
                id: "social-trader",
                name: "Social Trader",
                description: "Shared investment insights 20 times",
                category: .social,
                rarity: .epic,
                icon: "💬",
                isUnlocked: false,
                unlockedDate: nil,
                progress: 0.55,
                requirement: "Share 20 investment insights"
            ),

            // Milestones
            SimpleBadge(
                id: "30-days",
                name: "Monthly Regular",
                description: "Used NexusBank for 30 days",
                category: .milestones,
                rarity: .common,
                icon: "📅",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*28),
                progress: 1.0,
                requirement: "Use app for 30 days"
            ),
            SimpleBadge(
                id: "100-transactions",
                name: "Transaction Titan",
                description: "Completed 100 transactions",
                category: .milestones,
                rarity: .rare,
                icon: "⚙️",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*12),
                progress: 1.0,
                requirement: "Complete 100 transactions"
            ),
            SimpleBadge(
                id: "level-10",
                name: "Double Digits",
                description: "Reached level 10",
                category: .milestones,
                rarity: .epic,
                icon: "🔟",
                isUnlocked: true,
                unlockedDate: Date().addingTimeInterval(-60*60*24*8),
                progress: 1.0,
                requirement: "Reach level 10"
            ),
            SimpleBadge(
                id: "level-25",
                name: "Quarter Century",
                description: "Reached level 25",
                category: .milestones,
                rarity: .legendary,
                icon: "🏆",
                isUnlocked: false,
                unlockedDate: nil,
                progress: 0.60,
                requirement: "Reach level 25"
            )
        ]

        self.challenges = [
            SimpleChallenge(
                id: "daily-1",
                title: "Triple Tap",
                description: "Make 3 contactless payments today",
                type: .daily,
                progress: 0.67,
                target: 3,
                current: 2,
                reward: 50,
                expiresAt: Calendar.current.date(byAdding: .hour, value: 8, to: Date())!,
                isCompleted: false
            ),
            SimpleChallenge(
                id: "daily-2",
                title: "Budget Check",
                description: "Review your spending insights",
                type: .daily,
                progress: 1.0,
                target: 1,
                current: 1,
                reward: 30,
                expiresAt: Calendar.current.date(byAdding: .hour, value: 8, to: Date())!,
                isCompleted: true
            ),
            SimpleChallenge(
                id: "weekly-1",
                title: "Savings Sprint",
                description: "Save 5% of your weekly income",
                type: .weekly,
                progress: 0.42,
                target: 100,
                current: 42,
                reward: 200,
                expiresAt: Calendar.current.date(byAdding: .day, value: 3, to: Date())!,
                isCompleted: false
            ),
            SimpleChallenge(
                id: "weekly-2",
                title: "Investment Explorer",
                description: "Check 10 different investment opportunities",
                type: .weekly,
                progress: 0.80,
                target: 10,
                current: 8,
                reward: 150,
                expiresAt: Calendar.current.date(byAdding: .day, value: 3, to: Date())!,
                isCompleted: false
            ),
            SimpleChallenge(
                id: "monthly-1",
                title: "Portfolio Growth",
                description: "Grow your investment portfolio by 10%",
                type: .monthly,
                progress: 0.73,
                target: 100,
                current: 73,
                reward: 500,
                expiresAt: Calendar.current.date(byAdding: .day, value: 12, to: Date())!,
                isCompleted: false
            ),
            SimpleChallenge(
                id: "monthly-2",
                title: "Social Butterfly",
                description: "Share 5 financial insights with friends",
                type: .monthly,
                progress: 0.60,
                target: 5,
                current: 3,
                reward: 400,
                expiresAt: Calendar.current.date(byAdding: .day, value: 12, to: Date())!,
                isCompleted: false
            )
        ]

        self.leaderboard = [
            SimpleLeaderboardEntry(id: "1", rank: 1, username: "CryptoKing", avatar: "👑", points: 28450, level: 22, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "2", rank: 2, username: "NeonTrader", avatar: "⚡", points: 26800, level: 21, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "3", rank: 3, username: "QuantumSaver", avatar: "🌟", points: 24100, level: 19, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "4", rank: 4, username: "PixelBanker", avatar: "🎮", points: 22350, level: 18, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "5", rank: 5, username: "You", avatar: "🚀", points: 15750, level: 15, isCurrentUser: true),
            SimpleLeaderboardEntry(id: "6", rank: 6, username: "DataVault", avatar: "💾", points: 14200, level: 14, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "7", rank: 7, username: "CyberSaver", avatar: "🤖", points: 13800, level: 14, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "8", rank: 8, username: "MatrixMoney", avatar: "🔮", points: 12900, level: 13, isCurrentUser: false)
        ]

        self.friendsLeaderboard = [
            SimpleLeaderboardEntry(id: "f1", rank: 1, username: "Sarah_Tech", avatar: "👩‍💻", points: 18200, level: 16, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "f2", rank: 2, username: "You", avatar: "🚀", points: 15750, level: 15, isCurrentUser: true),
            SimpleLeaderboardEntry(id: "f3", rank: 3, username: "Mike_Crypto", avatar: "💎", points: 14900, level: 15, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "f4", rank: 4, username: "Anna_Saver", avatar: "🌸", points: 12400, level: 13, isCurrentUser: false),
            SimpleLeaderboardEntry(id: "f5", rank: 5, username: "Tom_Invest", avatar: "📈", points: 11200, level: 12, isCurrentUser: false)
        ]

        self.streaks = [
            StreakInfo(currentStreak: 12, longestStreak: 18, type: "Daily Login"),
            StreakInfo(currentStreak: 5, longestStreak: 9, type: "Saving Goal"),
            StreakInfo(currentStreak: 3, longestStreak: 7, type: "Budget Adherence")
        ]

        self.rewardItems = [
            // Cashback
            RewardItem(
                id: "cb1",
                name: "5% Cashback Boost",
                description: "Get 5% cashback on next purchase",
                cost: 500,
                category: .cashback,
                icon: "💰",
                availability: "Limited: 3 left"
            ),
            RewardItem(
                id: "cb2",
                name: "$25 Cashback",
                description: "Instant $25 cashback credit",
                cost: 2000,
                category: .cashback,
                icon: "💵",
                availability: "Always available"
            ),
            RewardItem(
                id: "cb3",
                name: "10% Dining Cashback",
                description: "10% cashback at restaurants",
                cost: 1000,
                category: .cashback,
                icon: "🍽️",
                availability: "Limited: 5 left"
            ),

            // Fee Waivers
            RewardItem(
                id: "fw1",
                name: "ATM Fee Waiver",
                description: "Waive ATM fees for 30 days",
                cost: 300,
                category: .feeWaivers,
                icon: "🏧",
                availability: "Always available"
            ),
            RewardItem(
                id: "fw2",
                name: "Wire Transfer Free",
                description: "One free wire transfer",
                cost: 800,
                category: .feeWaivers,
                icon: "🔄",
                availability: "Always available"
            ),
            RewardItem(
                id: "fw3",
                name: "Overdraft Protection",
                description: "Waive overdraft fees for 3 months",
                cost: 1500,
                category: .feeWaivers,
                icon: "🛡️",
                availability: "Limited: 2 left"
            ),

            // Premium Features
            RewardItem(
                id: "pf1",
                name: "Priority Support",
                description: "30 days of priority customer support",
                cost: 1200,
                category: .premiumFeatures,
                icon: "⭐",
                availability: "Always available"
            ),
            RewardItem(
                id: "pf2",
                name: "Advanced Analytics",
                description: "Unlock AI-powered insights for 60 days",
                cost: 2500,
                category: .premiumFeatures,
                icon: "📊",
                availability: "Limited: 10 left"
            ),
            RewardItem(
                id: "pf3",
                name: "Custom Card Design",
                description: "Design your own NexusBank card",
                cost: 3000,
                category: .premiumFeatures,
                icon: "💳",
                availability: "Limited: 1 left"
            ),

            // Partner Rewards
            RewardItem(
                id: "pr1",
                name: "Coffee Shop Voucher",
                description: "$10 voucher at partner cafes",
                cost: 600,
                category: .partnerRewards,
                icon: "☕",
                availability: "Limited: 15 left"
            ),
            RewardItem(
                id: "pr2",
                name: "Streaming Discount",
                description: "3 months 50% off streaming service",
                cost: 1800,
                category: .partnerRewards,
                icon: "🎬",
                availability: "Limited: 8 left"
            ),
            RewardItem(
                id: "pr3",
                name: "Fitness Membership",
                description: "1 month free gym membership",
                cost: 2200,
                category: .partnerRewards,
                icon: "💪",
                availability: "Limited: 5 left"
            )
        ]
    }

    // MARK: - Actions

    func completeChallenge(_ challenge: SimpleChallenge) {
        if let index = challenges.firstIndex(where: { $0.id == challenge.id }) {
            var updatedChallenge = challenge
            updatedChallenge = SimpleChallenge(
                id: updatedChallenge.id,
                title: updatedChallenge.title,
                description: updatedChallenge.description,
                type: updatedChallenge.type,
                progress: 1.0,
                target: updatedChallenge.target,
                current: updatedChallenge.target,
                reward: updatedChallenge.reward,
                expiresAt: updatedChallenge.expiresAt,
                isCompleted: true
            )
            challenges[index] = updatedChallenge
            gainXP(updatedChallenge.reward)
            totalPoints += updatedChallenge.reward
        }
    }

    func gainXP(_ amount: Int) {
        xpGainAmount = amount
        animatingXPGain = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.userLevel = UserLevel(
                level: self.userLevel.level,
                currentXP: self.userLevel.currentXP + amount,
                xpToNextLevel: self.userLevel.xpToNextLevel,
                title: self.userLevel.title
            )

            // Check for level up
            if self.userLevel.currentXP >= self.userLevel.xpToNextLevel {
                self.levelUp()
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.animatingXPGain = false
        }
    }

    func levelUp() {
        let newLevel = userLevel.level + 1
        let overflow = userLevel.currentXP - userLevel.xpToNextLevel
        let newXPRequired = calculateXPForLevel(newLevel + 1)

        userLevel = UserLevel(
            level: newLevel,
            currentXP: overflow,
            xpToNextLevel: newXPRequired,
            title: getLevelTitle(newLevel)
        )

        // Could trigger level-up animation/celebration here
    }

    func calculateXPForLevel(_ level: Int) -> Int {
        return 1000 + (level * 200)
    }

    func getLevelTitle(_ level: Int) -> String {
        switch level {
        case 1...5: return "Digital Novice"
        case 6...10: return "Byte Banker"
        case 11...15: return "Cyber Banker"
        case 16...20: return "Quantum Trader"
        case 21...25: return "Neural Investor"
        case 26...30: return "AI Financier"
        default: return "Nexus Master"
        }
    }

    func redeemReward(_ reward: RewardItem) {
        if totalPoints >= reward.cost {
            totalPoints -= reward.cost
            // Trigger redemption success animation
        }
    }

    func unlockBadge(_ badge: SimpleBadge) {
        if let index = badges.firstIndex(where: { $0.id == badge.id }) {
            badges[index] = SimpleBadge(
                id: badge.id,
                name: badge.name,
                description: badge.description,
                category: badge.category,
                rarity: badge.rarity,
                icon: badge.icon,
                isUnlocked: true,
                unlockedDate: Date(),
                progress: 1.0,
                requirement: badge.requirement
            )
            recentlyUnlockedBadge = badges[index]

            // Award XP based on rarity
            let xpReward: Int
            switch badge.rarity {
            case .common: xpReward = 100
            case .rare: xpReward = 250
            case .epic: xpReward = 500
            case .legendary: xpReward = 1000
            }
            gainXP(xpReward)
        }
    }

    func getBadgesByCategory(_ category: SimpleBadgeCategory) -> [SimpleBadge] {
        badges.filter { $0.category == category }
    }

    func getChallengesByType(_ type: SimpleChallengeType) -> [SimpleChallenge] {
        challenges.filter { $0.type == type }
    }
}
