//
//  Investment.swift
//  NexusBank
//
//  Created on 2025-12-12.
//  Copyright © 2025 NexusBank. All rights reserved.
//

import Foundation
import SwiftUI

/// Asset class for investments
enum AssetClass: String, Codable, CaseIterable {
    case stocks = "Stocks"
    case bonds = "Bonds"
    case mutualFunds = "Mutual Funds"
    case etf = "ETFs"
    case realEstate = "Real Estate"
    case commodities = "Commodities"
    case crypto = "Cryptocurrency"
    case alternatives = "Alternatives"
    case cash = "Cash"

    var icon: String {
        switch self {
        case .stocks: return "chart.line.uptrend.xyaxis"
        case .bonds: return "doc.text"
        case .mutualFunds: return "building.columns"
        case .etf: return "chart.bar"
        case .realEstate: return "house"
        case .commodities: return "cube"
        case .crypto: return "bitcoinsign.circle"
        case .alternatives: return "star"
        case .cash: return "dollarsign.circle"
        }
    }

    var color: Color {
        switch self {
        case .stocks: return .blue
        case .bonds: return .green
        case .mutualFunds: return .purple
        case .etf: return .orange
        case .realEstate: return .brown
        case .commodities: return .yellow
        case .crypto: return .cyan
        case .alternatives: return .pink
        case .cash: return .gray
        }
    }
}

/// Risk level of an investment
enum RiskLevel: String, Codable {
    case low = "Low"
    case moderate = "Moderate"
    case high = "High"
    case veryHigh = "Very High"

    var color: Color {
        switch self {
        case .low: return .green
        case .moderate: return .yellow
        case .high: return .orange
        case .veryHigh: return .red
        }
    }

    var icon: String {
        switch self {
        case .low: return "shield.checkered"
        case .moderate: return "shield"
        case .high: return "exclamationmark.shield"
        case .veryHigh: return "exclamationmark.triangle"
        }
    }
}

/// Investment performance metrics
struct InvestmentPerformance: Codable, Equatable {
    var dayChange: Decimal
    var dayChangePercent: Decimal
    var weekChange: Decimal
    var weekChangePercent: Decimal
    var monthChange: Decimal
    var monthChangePercent: Decimal
    var yearChange: Decimal
    var yearChangePercent: Decimal
    var allTimeChange: Decimal
    var allTimeChangePercent: Decimal

    var dayChangeFormatted: String {
        formatChange(dayChange, dayChangePercent)
    }

    var monthChangeFormatted: String {
        formatChange(monthChange, monthChangePercent)
    }

    var yearChangeFormatted: String {
        formatChange(yearChange, yearChangePercent)
    }

    private func formatChange(_ amount: Decimal, _ percent: Decimal) -> String {
        let sign = amount >= 0 ? "+" : ""
        let amountStr = String(format: "%.2f", NSDecimalNumber(decimal: amount).doubleValue)
        let percentStr = String(format: "%.2f", NSDecimalNumber(decimal: percent).doubleValue)
        return "\(sign)$\(amountStr) (\(sign)\(percentStr)%)"
    }
}

/// Individual investment holding
struct Investment: Identifiable, Codable, Equatable {
    let id: UUID
    var portfolioId: UUID
    var symbol: String // Ticker symbol
    var name: String
    var assetClass: AssetClass
    var quantity: Decimal
    var purchasePrice: Decimal
    var currentPrice: Decimal
    var purchaseDate: Date
    var currency: Currency
    var riskLevel: RiskLevel
    var performance: InvestmentPerformance
    var dividendYield: Decimal?
    var lastUpdated: Date

    var totalValue: Decimal {
        quantity * currentPrice
    }

    var costBasis: Decimal {
        quantity * purchasePrice
    }

    var unrealizedGain: Decimal {
        totalValue - costBasis
    }

    var unrealizedGainPercent: Decimal {
        guard costBasis > 0 else { return 0 }
        return ((unrealizedGain / costBasis) * 100)
    }

    var formattedValue: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: totalValue as NSDecimalNumber) ?? "0.00"
        return "\(currency.symbol)\(amount)"
    }

    var formattedGain: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let gain = formatter.string(from: unrealizedGain as NSDecimalNumber) ?? "0.00"
        let percent = String(format: "%.2f", NSDecimalNumber(decimal: unrealizedGainPercent).doubleValue)
        let sign = unrealizedGain >= 0 ? "+" : ""
        return "\(sign)\(currency.symbol)\(gain) (\(sign)\(percent)%)"
    }

    var isPositive: Bool {
        unrealizedGain >= 0
    }
}

/// Investment portfolio allocation
struct PortfolioAllocation: Codable, Equatable {
    var assetClass: AssetClass
    var value: Decimal
    var percentage: Decimal
    var targetPercentage: Decimal?

    var isRebalanceNeeded: Bool {
        guard let target = targetPercentage else { return false }
        return abs(percentage - target) > 5 // More than 5% deviation
    }
}

/// Investment portfolio
struct Portfolio: Identifiable, Codable, Equatable {
    let id: UUID
    var userId: UUID
    var accountId: UUID
    var name: String
    var description: String?
    var investments: [Investment]
    var totalValue: Decimal
    var cashBalance: Decimal
    var createdDate: Date
    var lastRebalancedDate: Date?
    var targetAllocations: [PortfolioAllocation]?
    var riskProfile: RiskLevel
    var currency: Currency

    var totalInvestedValue: Decimal {
        investments.reduce(Decimal.zero) { $0 + $1.totalValue }
    }

    var totalCostBasis: Decimal {
        investments.reduce(Decimal.zero) { $0 + $1.costBasis }
    }

    var totalUnrealizedGain: Decimal {
        totalInvestedValue - totalCostBasis
    }

    var totalUnrealizedGainPercent: Decimal {
        guard totalCostBasis > 0 else { return 0 }
        return ((totalUnrealizedGain / totalCostBasis) * 100)
    }

    var totalPortfolioValue: Decimal {
        totalInvestedValue + cashBalance
    }

    var currentAllocations: [PortfolioAllocation] {
        let grouped = Dictionary(grouping: investments) { $0.assetClass }
        return grouped.map { assetClass, investments in
            let value = investments.reduce(Decimal.zero) { $0 + $1.totalValue }
            let percentage = totalPortfolioValue > 0 ? (value / totalPortfolioValue * 100) : 0
            let targetPercentage = targetAllocations?.first(where: { $0.assetClass == assetClass })?.targetPercentage
            return PortfolioAllocation(
                assetClass: assetClass,
                value: value,
                percentage: percentage,
                targetPercentage: targetPercentage
            )
        }.sorted { $0.value > $1.value }
    }

    var formattedTotalValue: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: totalPortfolioValue as NSDecimalNumber) ?? "0.00"
        return "\(currency.symbol)\(amount)"
    }

    var formattedTotalGain: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let gain = formatter.string(from: totalUnrealizedGain as NSDecimalNumber) ?? "0.00"
        let percent = String(format: "%.2f", NSDecimalNumber(decimal: totalUnrealizedGainPercent).doubleValue)
        let sign = totalUnrealizedGain >= 0 ? "+" : ""
        return "\(sign)\(currency.symbol)\(gain) (\(sign)\(percent)%)"
    }

    var needsRebalancing: Bool {
        currentAllocations.contains { $0.isRebalanceNeeded }
    }
}

/// Market index for comparison
struct MarketIndex: Identifiable, Codable, Equatable {
    let id: UUID
    var symbol: String
    var name: String
    var currentValue: Decimal
    var dayChange: Decimal
    var dayChangePercent: Decimal
    var lastUpdated: Date

    var formattedValue: String {
        String(format: "%.2f", NSDecimalNumber(decimal: currentValue).doubleValue)
    }

    var formattedChange: String {
        let sign = dayChange >= 0 ? "+" : ""
        let change = String(format: "%.2f", NSDecimalNumber(decimal: dayChange).doubleValue)
        let percent = String(format: "%.2f", NSDecimalNumber(decimal: dayChangePercent).doubleValue)
        return "\(sign)\(change) (\(sign)\(percent)%)"
    }

    var isPositive: Bool {
        dayChange >= 0
    }
}

// MARK: - Sample Data
extension Investment {
    static let sampleApple = Investment(
        id: UUID(),
        portfolioId: UUID(),
        symbol: "AAPL",
        name: "Apple Inc.",
        assetClass: .stocks,
        quantity: 50,
        purchasePrice: 150.00,
        currentPrice: 178.50,
        purchaseDate: Calendar.current.date(byAdding: .month, value: -6, to: Date())!,
        currency: .usd,
        riskLevel: .moderate,
        performance: InvestmentPerformance(
            dayChange: 45.50,
            dayChangePercent: 0.51,
            weekChange: 120.00,
            weekChangePercent: 1.36,
            monthChange: 315.00,
            monthChangePercent: 3.65,
            yearChange: 1425.00,
            yearChangePercent: 19.0,
            allTimeChange: 1425.00,
            allTimeChangePercent: 19.0
        ),
        dividendYield: 0.52,
        lastUpdated: Date()
    )

    static let sampleVanguard = Investment(
        id: UUID(),
        portfolioId: UUID(),
        symbol: "VTI",
        name: "Vanguard Total Stock Market ETF",
        assetClass: .etf,
        quantity: 100,
        purchasePrice: 220.00,
        currentPrice: 235.75,
        purchaseDate: Calendar.current.date(byAdding: .year, value: -1, to: Date())!,
        currency: .usd,
        riskLevel: .moderate,
        performance: InvestmentPerformance(
            dayChange: 85.00,
            dayChangePercent: 0.36,
            weekChange: 225.00,
            weekChangePercent: 0.97,
            monthChange: 575.00,
            monthChangePercent: 2.50,
            yearChange: 1575.00,
            yearChangePercent: 7.16,
            allTimeChange: 1575.00,
            allTimeChangePercent: 7.16
        ),
        dividendYield: 1.35,
        lastUpdated: Date()
    )

    static let sampleTesla = Investment(
        id: UUID(),
        portfolioId: UUID(),
        symbol: "TSLA",
        name: "Tesla, Inc.",
        assetClass: .stocks,
        quantity: 25,
        purchasePrice: 240.00,
        currentPrice: 265.30,
        purchaseDate: Calendar.current.date(byAdding: .month, value: -3, to: Date())!,
        currency: .usd,
        riskLevel: .high,
        performance: InvestmentPerformance(
            dayChange: 78.50,
            dayChangePercent: 1.19,
            weekChange: 195.00,
            weekChangePercent: 3.02,
            monthChange: 632.50,
            monthChangePercent: 10.54,
            yearChange: 632.50,
            yearChangePercent: 10.54,
            allTimeChange: 632.50,
            allTimeChangePercent: 10.54
        ),
        dividendYield: nil,
        lastUpdated: Date()
    )

    static let sampleBond = Investment(
        id: UUID(),
        portfolioId: UUID(),
        symbol: "AGG",
        name: "iShares Core U.S. Aggregate Bond ETF",
        assetClass: .bonds,
        quantity: 200,
        purchasePrice: 105.00,
        currentPrice: 102.25,
        purchaseDate: Calendar.current.date(byAdding: .year, value: -2, to: Date())!,
        currency: .usd,
        riskLevel: .low,
        performance: InvestmentPerformance(
            dayChange: -15.00,
            dayChangePercent: -0.07,
            weekChange: -35.00,
            weekChangePercent: -0.17,
            monthChange: -125.00,
            monthChangePercent: -0.61,
            yearChange: -350.00,
            yearChangePercent: -1.69,
            allTimeChange: -550.00,
            allTimeChangePercent: -2.62
        ),
        dividendYield: 3.45,
        lastUpdated: Date()
    )

    static let sampleInvestments = [sampleApple, sampleVanguard, sampleTesla, sampleBond]
}

extension Portfolio {
    static let samplePortfolio = Portfolio(
        id: UUID(),
        userId: User.sampleWealth.id,
        accountId: Account.sampleInvestment.id,
        name: "Wealth Growth Portfolio",
        description: "Diversified growth-focused portfolio",
        investments: Investment.sampleInvestments,
        totalValue: 50782.50,
        cashBalance: 12500.00,
        createdDate: Calendar.current.date(byAdding: .year, value: -5, to: Date())!,
        lastRebalancedDate: Calendar.current.date(byAdding: .month, value: -3, to: Date())!,
        targetAllocations: [
            PortfolioAllocation(assetClass: .stocks, value: 0, percentage: 0, targetPercentage: 60),
            PortfolioAllocation(assetClass: .etf, value: 0, percentage: 0, targetPercentage: 25),
            PortfolioAllocation(assetClass: .bonds, value: 0, percentage: 0, targetPercentage: 10),
            PortfolioAllocation(assetClass: .cash, value: 0, percentage: 0, targetPercentage: 5)
        ],
        riskProfile: .moderate,
        currency: .usd
    )
}

extension MarketIndex {
    static let sp500 = MarketIndex(
        id: UUID(),
        symbol: "^GSPC",
        name: "S&P 500",
        currentValue: 4783.35,
        dayChange: 24.85,
        dayChangePercent: 0.52,
        lastUpdated: Date()
    )

    static let nasdaq = MarketIndex(
        id: UUID(),
        symbol: "^IXIC",
        name: "NASDAQ Composite",
        currentValue: 15095.14,
        dayChange: 85.34,
        dayChangePercent: 0.57,
        lastUpdated: Date()
    )

    static let dowJones = MarketIndex(
        id: UUID(),
        symbol: "^DJI",
        name: "Dow Jones Industrial Average",
        currentValue: 37305.16,
        dayChange: 123.45,
        dayChangePercent: 0.33,
        lastUpdated: Date()
    )

    static let sampleIndices = [sp500, nasdaq, dowJones]
}
