//
//  WealthViewModel.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import Foundation
import SwiftUI

struct WealthInvestment: Identifiable {
    let id = UUID()
    let symbol: String
    let name: String
    let type: InvestmentType
    let shares: Double
    let currentPrice: Double
    let purchasePrice: Double
    let historicalPrices: [Double]

    var value: Double {
        shares * currentPrice
    }

    var gain: Double {
        value - (shares * purchasePrice)
    }

    var gainPercent: Double {
        ((currentPrice - purchasePrice) / purchasePrice) * 100
    }

    var isGaining: Bool {
        gain >= 0
    }
}

enum InvestmentType: String, CaseIterable {
    case stock = "Stock"
    case etf = "ETF"
    case crypto = "Crypto"
    case bond = "Bond"

    var icon: String {
        switch self {
        case .stock: return "chart.line.uptrend.xyaxis"
        case .etf: return "building.columns"
        case .crypto: return "bitcoinsign.circle"
        case .bond: return "doc.text"
        }
    }

    var color: Color {
        switch self {
        case .stock: return .blue
        case .etf: return .purple
        case .crypto: return .orange
        case .bond: return .green
        }
    }
}

struct PortfolioStats {
    let totalValue: Double
    let totalGain: Double
    let gainPercent: Double
    let dayChange: Double
    let dayChangePercent: Double
}

class WealthViewModel: ObservableObject {
    @Published var investments: [WealthInvestment] = []
    @Published var portfolioStats: PortfolioStats
    @Published var selectedTimeRange: TimeRange = .oneMonth

    enum TimeRange: String, CaseIterable {
        case oneDay = "1D"
        case oneWeek = "1W"
        case oneMonth = "1M"
        case threeMonths = "3M"
        case oneYear = "1Y"
        case all = "All"
    }

    init() {
        // Initialize with stubbed data
        let stubInvestments = Self.generateStubInvestments()
        self.investments = stubInvestments
        self.portfolioStats = Self.calculatePortfolioStats(investments: stubInvestments)
    }

    static func generateStubInvestments() -> [WealthInvestment] {
        [
            // Stocks
            WealthInvestment(
                symbol: "AAPL",
                name: "Apple Inc.",
                type: .stock,
                shares: 45,
                currentPrice: 195.89,
                purchasePrice: 172.50,
                historicalPrices: generateHistoricalPrices(base: 195.89, days: 90, volatility: 0.02)
            ),
            WealthInvestment(
                symbol: "MSFT",
                name: "Microsoft Corp.",
                type: .stock,
                shares: 30,
                currentPrice: 378.91,
                purchasePrice: 342.00,
                historicalPrices: generateHistoricalPrices(base: 378.91, days: 90, volatility: 0.018)
            ),
            WealthInvestment(
                symbol: "GOOGL",
                name: "Alphabet Inc.",
                type: .stock,
                shares: 50,
                currentPrice: 142.65,
                purchasePrice: 128.20,
                historicalPrices: generateHistoricalPrices(base: 142.65, days: 90, volatility: 0.022)
            ),
            WealthInvestment(
                symbol: "NVDA",
                name: "NVIDIA Corp.",
                type: .stock,
                shares: 20,
                currentPrice: 495.22,
                purchasePrice: 380.50,
                historicalPrices: generateHistoricalPrices(base: 495.22, days: 90, volatility: 0.035)
            ),
            WealthInvestment(
                symbol: "TSLA",
                name: "Tesla Inc.",
                type: .stock,
                shares: 25,
                currentPrice: 242.84,
                purchasePrice: 195.00,
                historicalPrices: generateHistoricalPrices(base: 242.84, days: 90, volatility: 0.04)
            ),

            // ETFs
            WealthInvestment(
                symbol: "SPY",
                name: "SPDR S&P 500 ETF",
                type: .etf,
                shares: 100,
                currentPrice: 475.89,
                purchasePrice: 445.20,
                historicalPrices: generateHistoricalPrices(base: 475.89, days: 90, volatility: 0.012)
            ),
            WealthInvestment(
                symbol: "VTI",
                name: "Vanguard Total Stock Market ETF",
                type: .etf,
                shares: 80,
                currentPrice: 245.67,
                purchasePrice: 228.90,
                historicalPrices: generateHistoricalPrices(base: 245.67, days: 90, volatility: 0.013)
            ),
            WealthInvestment(
                symbol: "QQQ",
                name: "Invesco QQQ Trust",
                type: .etf,
                shares: 60,
                currentPrice: 395.45,
                purchasePrice: 365.00,
                historicalPrices: generateHistoricalPrices(base: 395.45, days: 90, volatility: 0.02)
            ),

            // Crypto
            WealthInvestment(
                symbol: "BTC",
                name: "Bitcoin",
                type: .crypto,
                shares: 0.5,
                currentPrice: 43250.00,
                purchasePrice: 35000.00,
                historicalPrices: generateHistoricalPrices(base: 43250.00, days: 90, volatility: 0.05)
            ),
            WealthInvestment(
                symbol: "ETH",
                name: "Ethereum",
                type: .crypto,
                shares: 3.2,
                currentPrice: 2280.50,
                purchasePrice: 1850.00,
                historicalPrices: generateHistoricalPrices(base: 2280.50, days: 90, volatility: 0.055)
            ),
            WealthInvestment(
                symbol: "SOL",
                name: "Solana",
                type: .crypto,
                shares: 50,
                currentPrice: 98.75,
                purchasePrice: 72.00,
                historicalPrices: generateHistoricalPrices(base: 98.75, days: 90, volatility: 0.07)
            ),

            // Bonds
            WealthInvestment(
                symbol: "AGG",
                name: "iShares Core U.S. Aggregate Bond ETF",
                type: .bond,
                shares: 200,
                currentPrice: 98.45,
                purchasePrice: 96.20,
                historicalPrices: generateHistoricalPrices(base: 98.45, days: 90, volatility: 0.005)
            ),
            WealthInvestment(
                symbol: "BND",
                name: "Vanguard Total Bond Market ETF",
                type: .bond,
                shares: 150,
                currentPrice: 72.89,
                purchasePrice: 71.50,
                historicalPrices: generateHistoricalPrices(base: 72.89, days: 90, volatility: 0.004)
            )
        ]
    }

    static func generateHistoricalPrices(base: Double, days: Int, volatility: Double) -> [Double] {
        var prices: [Double] = []
        var currentPrice = base * 0.85 // Start 15% lower

        for _ in 0..<days {
            let change = Double.random(in: -volatility...volatility)
            currentPrice *= (1 + change)
            prices.append(currentPrice)
        }

        // Normalize to end at base price
        let scaleFactor = base / prices.last!
        return prices.map { $0 * scaleFactor }
    }

    static func calculatePortfolioStats(investments: [WealthInvestment]) -> PortfolioStats {
        let totalValue = investments.reduce(0) { $0 + $1.value }
        let totalGain = investments.reduce(0) { $0 + $1.gain }
        let totalCost = investments.reduce(0) { $0 + ($1.shares * $1.purchasePrice) }
        let gainPercent = totalCost > 0 ? (totalGain / totalCost) * 100 : 0

        // Calculate day change (simulated)
        let dayChange = totalValue * Double.random(in: -0.015...0.02)
        let dayChangePercent = (dayChange / (totalValue - dayChange)) * 100

        return PortfolioStats(
            totalValue: totalValue,
            totalGain: totalGain,
            gainPercent: gainPercent,
            dayChange: dayChange,
            dayChangePercent: dayChangePercent
        )
    }

    func getInvestmentsByType(_ type: InvestmentType) -> [WealthInvestment] {
        investments.filter { $0.type == type }
    }

    func getValueByType(_ type: InvestmentType) -> Double {
        getInvestmentsByType(type).reduce(0) { $0 + $1.value }
    }

    func getAssetAllocation() -> [(type: InvestmentType, percentage: Double)] {
        let total = portfolioStats.totalValue
        return InvestmentType.allCases.map { type in
            let value = getValueByType(type)
            let percentage = total > 0 ? (value / total) * 100 : 0
            return (type: type, percentage: percentage)
        }.filter { $0.percentage > 0 }
    }

    func getTopPerformers(limit: Int = 5) -> [WealthInvestment] {
        investments.sorted { $0.gainPercent > $1.gainPercent }.prefix(limit).map { $0 }
    }

    func getTopLosers(limit: Int = 5) -> [WealthInvestment] {
        investments.sorted { $0.gainPercent < $1.gainPercent }.prefix(limit).map { $0 }
    }

    func refreshData() {
        // Simulate data refresh
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            self.portfolioStats = Self.calculatePortfolioStats(investments: self.investments)
        }
    }
}
