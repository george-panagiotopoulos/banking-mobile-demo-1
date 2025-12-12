//
//  Gamification.swift
//  NexusBank
//
//  Created on 2025-12-12.
//  Copyright © 2025 NexusBank. All rights reserved.
//

import Foundation
import SwiftUI

/// Badge category
enum BadgeCategory: String, Codable, CaseIterable {
    case savings = "Savings"
    case spending = "Spending"
    case investment = "Investment"
    case social = "Social"
    case lifestyle = "Lifestyle"
    case milestone = "Milestone"
    case special = "Special"

    var color: Color {
        switch self {
        case .savings: return .green
        case .spending: return .blue
        case .investment: return .purple
        case .social: return .pink
        case .lifestyle: return .orange
        case .milestone: return .gold
        case .special: return .red
        }
    }
}

/// Badge rarity level
enum BadgeRarity: String, Codable {
    case common = "Common"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"

    var color: Color {
        switch self {
        case .common: return .gray
        case .rare: return .blue
        case .epic: return .purple
        case .legendary: return .gold
        }
    }

    var pointsMultiplier: Decimal {
        switch self {
        case .common: return 1.0
        case .rare: return 1.5
        case .epic: return 2.0
        case .legendary: return 3.0
        }
    }
}

/// Achievement badge
struct Badge: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var description: String
    var category: BadgeCategory
    var rarity: BadgeRarity
    var iconName: String
    var pointsAwarded: Int
    var requirement: String
    var isUnlocked: Bool
    var unlockedDate: Date?
    var progress: Double? // 0.0 to 1.0 for tracking progress
    var tier: Int? // For multi-tier badges (Bronze, Silver, Gold)

    var formattedProgress: String {
        guard let progress = progress else { return "" }
        return String(format: "%.0f%%", progress * 100)
    }

    var tierName: String? {
        guard let tier = tier else { return nil }
        switch tier {
        case 1: return "Bronze"
        case 2: return "Silver"
        case 3: return "Gold"
        case 4: return "Platinum"
        default: return "Level \(tier)"
        }
    }
}

/// Challenge difficulty
enum ChallengeDifficulty: String, Codable {
    case easy = "Easy"
    case medium = "Medium"
    case hard = "Hard"
    case expert = "Expert"

    var color: Color {
        switch self {
        case .easy: return .green
        case .medium: return .yellow
        case .hard: return .orange
        case .expert: return .red
        }
    }

    var pointsMultiplier: Decimal {
        switch self {
        case .easy: return 1.0
        case .medium: return 1.5
        case .hard: return 2.0
        case .expert: return 3.0
        }
    }
}

/// Challenge status
enum ChallengeStatus: String, Codable {
    case active = "Active"
    case completed = "Completed"
    case expired = "Expired"
    case failed = "Failed"

    var color: Color {
        switch self {
        case .active: return .blue
        case .completed: return .green
        case .expired: return .gray
        case .failed: return .red
        }
    }
}

/// Time-limited challenge
struct Challenge: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var description: String
    var category: BadgeCategory
    var difficulty: ChallengeDifficulty
    var status: ChallengeStatus
    var pointsReward: Int
    var bonusPoints: Int?
    var startDate: Date
    var endDate: Date
    var progress: Double // 0.0 to 1.0
    var targetValue: Decimal
    var currentValue: Decimal
    var requirements: [String]
    var badge: Badge? // Optional badge reward

    var formattedProgress: String {
        String(format: "%.0f%%", progress * 100)
    }

    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: endDate).day ?? 0
    }

    var isActive: Bool {
        status == .active && Date() < endDate
    }

    var isCompleted: Bool {
        status == .completed
    }

    var totalPossiblePoints: Int {
        pointsReward + (bonusPoints ?? 0)
    }
}

/// Streak tracking
struct Streak: Codable, Equatable {
    var type: StreakType
    var currentStreak: Int
    var longestStreak: Int
    var lastActivityDate: Date
    var isActive: Bool

    enum StreakType: String, Codable {
        case dailyLogin = "Daily Login"
        case savings = "Daily Savings"
        case budgetCompliance = "Budget Compliance"
        case investmentCheck = "Investment Check"
        case goalProgress = "Goal Progress"

        var icon: String {
            switch self {
            case .dailyLogin: return "calendar"
            case .savings: return "dollarsign.circle"
            case .budgetCompliance: return "chart.pie"
            case .investmentCheck: return "chart.line.uptrend.xyaxis"
            case .goalProgress: return "target"
            }
        }

        var pointsPerDay: Int {
            switch self {
            case .dailyLogin: return 5
            case .savings: return 10
            case .budgetCompliance: return 15
            case .investmentCheck: return 20
            case .goalProgress: return 25
            }
        }
    }

    var totalPointsEarned: Int {
        currentStreak * type.pointsPerDay
    }

    mutating func incrementStreak() {
        currentStreak += 1
        longestStreak = max(longestStreak, currentStreak)
        lastActivityDate = Date()
        isActive = true
    }

    mutating func breakStreak() {
        currentStreak = 0
        isActive = false
    }
}

/// Achievement points and level
struct GamificationProfile: Identifiable, Codable, Equatable {
    let id: UUID
    var userId: UUID
    var totalPoints: Int
    var level: Int
    var pointsToNextLevel: Int
    var badges: [Badge]
    var activeChallenges: [Challenge]
    var completedChallenges: [Challenge]
    var streaks: [Streak]
    var rank: Int? // Global ranking
    var percentile: Double? // Top X% of users

    var unlockedBadgesCount: Int {
        badges.filter { $0.isUnlocked }.count
    }

    var totalBadgesCount: Int {
        badges.count
    }

    var activeChallengesCount: Int {
        activeChallenges.filter { $0.isActive }.count
    }

    var activeStreaksCount: Int {
        streaks.filter { $0.isActive }.count
    }

    var longestActiveStreak: Streak? {
        streaks.filter { $0.isActive }.max(by: { $0.currentStreak < $1.currentStreak })
    }

    var levelProgress: Double {
        guard pointsToNextLevel > 0 else { return 0 }
        let pointsInCurrentLevel = totalPoints - (pointsForLevel(level))
        let pointsNeededForLevel = pointsToNextLevel
        return Double(pointsInCurrentLevel) / Double(pointsNeededForLevel)
    }

    func pointsForLevel(_ level: Int) -> Int {
        // Exponential progression: level 1 = 0, level 2 = 100, level 3 = 250, etc.
        if level <= 1 { return 0 }
        return Int(pow(Double(level - 1), 1.5) * 100)
    }

    var formattedLevelProgress: String {
        String(format: "%.0f%%", levelProgress * 100)
    }

    var formattedRank: String {
        guard let rank = rank else { return "Unranked" }
        return "#\(rank)"
    }

    var formattedPercentile: String {
        guard let percentile = percentile else { return "" }
        return String(format: "Top %.1f%%", percentile)
    }
}

/// Leaderboard entry
struct LeaderboardEntry: Identifiable, Codable, Equatable {
    let id: UUID
    var userId: UUID
    var userName: String
    var userInitials: String
    var profileImageURL: String?
    var rank: Int
    var points: Int
    var level: Int
    var badgeCount: Int
    var tier: UserTier

    var rankDisplay: String {
        switch rank {
        case 1: return "🥇"
        case 2: return "🥈"
        case 3: return "🥉"
        default: return "#\(rank)"
        }
    }
}

/// Reward that can be redeemed with points
struct Reward: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var description: String
    var category: RewardCategory
    var pointsCost: Int
    var cashValue: Decimal?
    var currency: Currency
    var imageURL: String?
    var expirationDate: Date?
    var quantity: Int? // Limited quantity
    var requiredLevel: Int?
    var requiredTier: UserTier?
    var termsAndConditions: String?

    enum RewardCategory: String, Codable {
        case cashback = "Cashback"
        case travel = "Travel"
        case shopping = "Shopping"
        case dining = "Dining"
        case entertainment = "Entertainment"
        case charity = "Charity"
        case exclusive = "Exclusive"

        var icon: String {
            switch self {
            case .cashback: return "dollarsign.circle"
            case .travel: return "airplane"
            case .shopping: return "bag"
            case .dining: return "fork.knife"
            case .entertainment: return "tv"
            case .charity: return "heart.circle"
            case .exclusive: return "star.circle"
            }
        }

        var color: Color {
            switch self {
            case .cashback: return .green
            case .travel: return .blue
            case .shopping: return .purple
            case .dining: return .orange
            case .entertainment: return .red
            case .charity: return .pink
            case .exclusive: return .gold
            }
        }
    }

    var formattedCost: String {
        "\(pointsCost.formatted()) pts"
    }

    var formattedValue: String? {
        guard let value = cashValue else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: value as NSDecimalNumber) ?? "0.00"
        return "\(currency.symbol)\(amount)"
    }

    var isAvailable: Bool {
        if let expiration = expirationDate, expiration < Date() {
            return false
        }
        if let qty = quantity, qty <= 0 {
            return false
        }
        return true
    }
}

// MARK: - Sample Data
extension Badge {
    static let sampleSavingsStarter = Badge(
        id: UUID(),
        name: "Savings Starter",
        description: "Save your first $100",
        category: .savings,
        rarity: .common,
        iconName: "dollarsign.circle",
        pointsAwarded: 50,
        requirement: "Save $100",
        isUnlocked: true,
        unlockedDate: Calendar.current.date(byAdding: .month, value: -2, to: Date())!,
        progress: 1.0,
        tier: 1
    )

    static let sampleInvestmentPro = Badge(
        id: UUID(),
        name: "Investment Pro",
        description: "Maintain a diversified portfolio for 6 months",
        category: .investment,
        rarity: .epic,
        iconName: "chart.line.uptrend.xyaxis",
        pointsAwarded: 500,
        requirement: "6 months of active investing",
        isUnlocked: true,
        unlockedDate: Calendar.current.date(byAdding: .weekOfYear, value: -2, to: Date())!,
        progress: 1.0,
        tier: 3
    )

    static let sampleBudgetMaster = Badge(
        id: UUID(),
        name: "Budget Master",
        description: "Stay within budget for 3 consecutive months",
        category: .spending,
        rarity: .rare,
        iconName: "chart.pie",
        pointsAwarded: 250,
        requirement: "3 months budget compliance",
        isUnlocked: false,
        unlockedDate: nil,
        progress: 0.67,
        tier: 2
    )

    static let sampleLifestyleExplorer = Badge(
        id: UUID(),
        name: "Lifestyle Explorer",
        description: "Book 5 lifestyle services",
        category: .lifestyle,
        rarity: .rare,
        iconName: "star.circle",
        pointsAwarded: 200,
        requirement: "Book 5 services",
        isUnlocked: false,
        unlockedDate: nil,
        progress: 0.40,
        tier: 1
    )

    static let sampleLegendary = Badge(
        id: UUID(),
        name: "Financial Legend",
        description: "Reach level 50 and unlock all achievements",
        category: .milestone,
        rarity: .legendary,
        iconName: "crown",
        pointsAwarded: 2000,
        requirement: "Level 50 + All achievements",
        isUnlocked: false,
        unlockedDate: nil,
        progress: 0.12,
        tier: 4
    )

    static let sampleBadges = [
        sampleSavingsStarter,
        sampleInvestmentPro,
        sampleBudgetMaster,
        sampleLifestyleExplorer,
        sampleLegendary
    ]
}

extension Challenge {
    static let sampleSavingsChallenge = Challenge(
        id: UUID(),
        title: "December Savings Sprint",
        description: "Save $500 this month to win bonus points",
        category: .savings,
        difficulty: .medium,
        status: .active,
        pointsReward: 300,
        bonusPoints: 100,
        startDate: Calendar.current.date(from: DateComponents(year: 2025, month: 12, day: 1))!,
        endDate: Calendar.current.date(from: DateComponents(year: 2025, month: 12, day: 31))!,
        progress: 0.68,
        targetValue: 500.00,
        currentValue: 340.00,
        requirements: ["Save $500 by end of December", "Maintain minimum balance", "No early withdrawals"]
    )

    static let sampleInvestmentChallenge = Challenge(
        id: UUID(),
        title: "Portfolio Diversification",
        description: "Invest in 3 different asset classes",
        category: .investment,
        difficulty: .hard,
        status: .active,
        pointsReward: 500,
        bonusPoints: 200,
        startDate: Date(),
        endDate: Calendar.current.date(byAdding: .month, value: 1, to: Date())!,
        progress: 0.33,
        targetValue: 3,
        currentValue: 1,
        requirements: ["Invest in stocks", "Invest in bonds", "Invest in ETFs or mutual funds"],
        badge: Badge(
            id: UUID(),
            name: "Diversification Master",
            description: "Successfully diversified portfolio",
            category: .investment,
            rarity: .epic,
            iconName: "chart.bar",
            pointsAwarded: 500,
            requirement: "Diversify portfolio",
            isUnlocked: false,
            unlockedDate: nil,
            progress: nil,
            tier: nil
        )
    )

    static let sampleChallenges = [sampleSavingsChallenge, sampleInvestmentChallenge]
}

extension Streak {
    static let sampleDailyLogin = Streak(
        type: .dailyLogin,
        currentStreak: 15,
        longestStreak: 32,
        lastActivityDate: Date(),
        isActive: true
    )

    static let sampleSavingsStreak = Streak(
        type: .savings,
        currentStreak: 7,
        longestStreak: 14,
        lastActivityDate: Date(),
        isActive: true
    )

    static let sampleStreaks = [sampleDailyLogin, sampleSavingsStreak]
}

extension GamificationProfile {
    static let sampleProfile = GamificationProfile(
        id: UUID(),
        userId: User.sampleWealth.id,
        totalPoints: 3450,
        level: 12,
        pointsToNextLevel: 550,
        badges: Badge.sampleBadges,
        activeChallenges: Challenge.sampleChallenges,
        completedChallenges: [],
        streaks: Streak.sampleStreaks,
        rank: 247,
        percentile: 8.5
    )
}

extension LeaderboardEntry {
    static let sampleEntries = [
        LeaderboardEntry(id: UUID(), userId: UUID(), userName: "Alex Johnson", userInitials: "AJ", profileImageURL: nil, rank: 1, points: 8950, level: 24, badgeCount: 42, tier: .privateBanking),
        LeaderboardEntry(id: UUID(), userId: UUID(), userName: "Sarah Chen", userInitials: "SC", profileImageURL: nil, rank: 2, points: 7820, level: 21, badgeCount: 38, tier: .wealth),
        LeaderboardEntry(id: UUID(), userId: UUID(), userName: "Marcus Wellington", userInitials: "MW", profileImageURL: nil, rank: 3, points: 6540, level: 19, badgeCount: 35, tier: .privateBanking),
        LeaderboardEntry(id: UUID(), userId: User.sampleWealth.id, userName: User.sampleWealth.fullName, userInitials: User.sampleWealth.initials, profileImageURL: nil, rank: 247, points: 3450, level: 12, badgeCount: 18, tier: .wealth)
    ]
}

extension Reward {
    static let sampleCashback = Reward(
        id: UUID(),
        name: "$25 Account Credit",
        description: "Get $25 credited to your account instantly",
        category: .cashback,
        pointsCost: 2500,
        cashValue: 25.00,
        currency: .usd,
        imageURL: nil,
        expirationDate: nil,
        quantity: nil,
        requiredLevel: 5,
        requiredTier: nil,
        termsAndConditions: "Credit will be applied to your primary checking account within 24 hours."
    )

    static let sampleTravel = Reward(
        id: UUID(),
        name: "Airport Lounge Access",
        description: "One-time access to premium airport lounges worldwide",
        category: .travel,
        pointsCost: 1500,
        cashValue: 50.00,
        currency: .usd,
        imageURL: nil,
        expirationDate: Calendar.current.date(byAdding: .month, value: 6, to: Date())!,
        quantity: 25,
        requiredLevel: 8,
        requiredTier: .wealth,
        termsAndConditions: "Valid for one-time access. Must be used within 6 months of redemption."
    )

    static let sampleRewards = [sampleCashback, sampleTravel]
}
