import SwiftUI
import Combine

/// Profile view model managing user profile state and data
@MainActor
class ProfileViewModel: ObservableObject {
    // MARK: - Published Properties

    @Published var userName: String = "Alexander Chen"
    @Published var userEmail: String = "alexander.chen@nexusbank.com"
    @Published var userTier: BankingTier = .wealth
    @Published var memberSince: Date = Calendar.current.date(byAdding: .year, value: -3, to: Date()) ?? Date()

    // Account data
    @Published var accounts: [AccountSummary] = []
    @Published var totalBalance: Double = 0.0
    @Published var monthlySpending: Double = 0.0
    @Published var savingsRate: Double = 0.0

    // Gamification
    @Published var currentLevel: Int = 12
    @Published var totalPoints: Int = 8450
    @Published var pointsToNextLevel: Int = 1550
    @Published var achievements: [Achievement] = []
    @Published var unlockedBadges: Int = 0

    // UI State
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showingSettings: Bool = false

    // MARK: - Initialization

    init() {
        loadProfileData()
    }

    // MARK: - Data Loading

    func loadProfileData() {
        isLoading = true

        // Simulate network delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
            self?.loadAccounts()
            self?.loadGamificationData()
            self?.calculateStats()
            self?.isLoading = false
        }
    }

    private func loadAccounts() {
        accounts = [
            AccountSummary(
                id: "1",
                type: "Wealth Account",
                accountNumber: "****5678",
                balance: 125000.50,
                currency: "$",
                icon: "star.circle.fill",
                isActive: true
            ),
            AccountSummary(
                id: "2",
                type: "Investment Portfolio",
                accountNumber: "****9012",
                balance: 287500.00,
                currency: "$",
                icon: "chart.line.uptrend.xyaxis.circle.fill",
                isActive: true
            ),
            AccountSummary(
                id: "3",
                type: "Savings Account",
                accountNumber: "****3456",
                balance: 45000.00,
                currency: "$",
                icon: "piggybank.fill",
                isActive: true
            )
        ]
    }

    private func loadGamificationData() {
        achievements = [
            Achievement(
                id: "1",
                title: "Early Investor",
                description: "Made your first investment",
                icon: "chart.bar.fill",
                dateEarned: Date(),
                category: .investment
            ),
            Achievement(
                id: "2",
                title: "Savings Master",
                description: "Maintained 20% savings rate for 6 months",
                icon: "trophy.fill",
                dateEarned: Calendar.current.date(byAdding: .month, value: -2, to: Date()) ?? Date(),
                category: .savings
            ),
            Achievement(
                id: "3",
                title: "Budget Guru",
                description: "Stayed under budget for 3 consecutive months",
                icon: "checkmark.seal.fill",
                dateEarned: Calendar.current.date(byAdding: .month, value: -1, to: Date()) ?? Date(),
                category: .budgeting
            )
        ]
        unlockedBadges = achievements.count
    }

    private func calculateStats() {
        totalBalance = accounts.reduce(0) { $0 + $1.balance }
        monthlySpending = 8450.75 // Mock data
        savingsRate = 22.5 // Mock data (percentage)
    }

    // MARK: - Computed Properties

    var formattedTotalBalance: String {
        formatCurrency(totalBalance)
    }

    var formattedMonthlySpending: String {
        formatCurrency(monthlySpending)
    }

    var formattedSavingsRate: String {
        String(format: "%.1f%%", savingsRate)
    }

    var levelProgress: Double {
        let totalPointsForLevel = Double(pointsToNextLevel + totalPoints)
        return totalPointsForLevel > 0 ? Double(totalPoints) / totalPointsForLevel : 0
    }

    var tierBenefits: [TierBenefit] {
        switch userTier {
        case .retail:
            return [
                TierBenefit(title: "Standard Support", icon: "message.fill"),
                TierBenefit(title: "Basic Analytics", icon: "chart.bar.fill"),
                TierBenefit(title: "Mobile Banking", icon: "iphone")
            ]
        case .wealth:
            return [
                TierBenefit(title: "Priority Support", icon: "star.fill"),
                TierBenefit(title: "Advanced Analytics", icon: "chart.line.uptrend.xyaxis"),
                TierBenefit(title: "Investment Advisor", icon: "person.fill"),
                TierBenefit(title: "Exclusive Rewards", icon: "gift.fill")
            ]
        case .privateBanking:
            return [
                TierBenefit(title: "Dedicated Manager", icon: "crown.fill"),
                TierBenefit(title: "Concierge Service", icon: "bell.fill"),
                TierBenefit(title: "Private Events", icon: "sparkles"),
                TierBenefit(title: "Premium Rates", icon: "percent"),
                TierBenefit(title: "Global Access", icon: "globe")
            ]
        }
    }

    // MARK: - Helper Methods

    private func formatCurrency(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencySymbol = "$"
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$0"
    }

    func refreshProfile() {
        loadProfileData()
    }
}

// MARK: - Supporting Models

enum BankingTier: String, CaseIterable {
    case retail = "Retail Banking"
    case wealth = "Wealth Management"
    case privateBanking = "Private Banking"

    var color: Color {
        switch self {
        case .retail: return Color(hex: "00F5FF")
        case .wealth: return Color(hex: "7B2FF7")
        case .privateBanking: return Color(hex: "FFD700")
        }
    }

    var icon: String {
        switch self {
        case .retail: return "person.circle.fill"
        case .wealth: return "star.circle.fill"
        case .privateBanking: return "crown.fill"
        }
    }
}

struct AccountSummary: Identifiable {
    let id: String
    let type: String
    let accountNumber: String
    let balance: Double
    let currency: String
    let icon: String
    let isActive: Bool
}

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let icon: String
    let dateEarned: Date
    let category: AchievementCategory
}

enum AchievementCategory {
    case investment
    case savings
    case budgeting
    case spending
    case rewards
}

struct TierBenefit {
    let title: String
    let icon: String
}
