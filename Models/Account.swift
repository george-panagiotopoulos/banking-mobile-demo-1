//
//  Account.swift
//  NexusBank
//
//  Created on 2025-12-12.
//  Copyright © 2025 NexusBank. All rights reserved.
//

import Foundation
import SwiftUI

/// Type of bank account
enum AccountType: String, Codable, CaseIterable {
    case checking = "Checking"
    case savings = "Savings"
    case investment = "Investment"
    case credit = "Credit Card"
    case loan = "Loan"
    case mortgage = "Mortgage"

    var icon: String {
        switch self {
        case .checking: return "banknote"
        case .savings: return "dollarsign.circle"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .credit: return "creditcard"
        case .loan: return "doc.text"
        case .mortgage: return "house"
        }
    }

    var color: Color {
        switch self {
        case .checking: return .blue
        case .savings: return .green
        case .investment: return .purple
        case .credit: return .orange
        case .loan: return .red
        case .mortgage: return .brown
        }
    }
}

/// Account status
enum AccountStatus: String, Codable {
    case active = "Active"
    case frozen = "Frozen"
    case closed = "Closed"
    case pending = "Pending"

    var color: Color {
        switch self {
        case .active: return .green
        case .frozen: return .orange
        case .closed: return .gray
        case .pending: return .yellow
        }
    }
}

/// Supported currencies
enum Currency: String, Codable, CaseIterable {
    case usd = "USD"
    case eur = "EUR"
    case gbp = "GBP"
    case jpy = "JPY"
    case chf = "CHF"
    case cad = "CAD"
    case aud = "AUD"

    var symbol: String {
        switch self {
        case .usd: return "$"
        case .eur: return "€"
        case .gbp: return "£"
        case .jpy: return "¥"
        case .chf: return "CHF"
        case .cad: return "C$"
        case .aud: return "A$"
        }
    }

    var name: String {
        switch self {
        case .usd: return "US Dollar"
        case .eur: return "Euro"
        case .gbp: return "British Pound"
        case .jpy: return "Japanese Yen"
        case .chf: return "Swiss Franc"
        case .cad: return "Canadian Dollar"
        case .aud: return "Australian Dollar"
        }
    }
}

/// Account features and capabilities
struct AccountFeatures: Codable, Equatable {
    var overdraftProtection: Bool
    var interestBearing: Bool
    var rewardsEnabled: Bool
    var internationalTransfers: Bool
    var atmWithdrawals: Bool
    var checkWriting: Bool

    static let standardChecking = AccountFeatures(
        overdraftProtection: true,
        interestBearing: false,
        rewardsEnabled: false,
        internationalTransfers: true,
        atmWithdrawals: true,
        checkWriting: true
    )

    static let premiumSavings = AccountFeatures(
        overdraftProtection: false,
        interestBearing: true,
        rewardsEnabled: true,
        internationalTransfers: true,
        atmWithdrawals: true,
        checkWriting: false
    )

    static let investmentAccount = AccountFeatures(
        overdraftProtection: false,
        interestBearing: true,
        rewardsEnabled: false,
        internationalTransfers: true,
        atmWithdrawals: false,
        checkWriting: false
    )
}

/// Represents a bank account
struct Account: Identifiable, Codable, Equatable {
    let id: UUID
    var userId: UUID
    var accountNumber: String
    var iban: String?
    var swiftCode: String?
    var accountType: AccountType
    var accountName: String
    var balance: Decimal
    var availableBalance: Decimal
    var currency: Currency
    var status: AccountStatus
    var interestRate: Decimal?
    var openedDate: Date
    var lastActivityDate: Date?
    var features: AccountFeatures
    var minimumBalance: Decimal?
    var overdraftLimit: Decimal?
    var cardNumber: String? // For credit/debit cards
    var routingNumber: String?

    var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: balance as NSDecimalNumber) ?? "0.00"
        return "\(currency.symbol)\(amount)"
    }

    var formattedAvailableBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: availableBalance as NSDecimalNumber) ?? "0.00"
        return "\(currency.symbol)\(amount)"
    }

    var maskedAccountNumber: String {
        guard accountNumber.count >= 4 else { return accountNumber }
        let lastFour = accountNumber.suffix(4)
        return "****\(lastFour)"
    }

    var maskedCardNumber: String? {
        guard let cardNumber = cardNumber, cardNumber.count >= 4 else { return nil }
        let lastFour = cardNumber.suffix(4)
        return "**** **** **** \(lastFour)"
    }

    var isOverdrawn: Bool {
        balance < 0
    }

    var isNearMinimumBalance: Bool {
        guard let minBalance = minimumBalance else { return false }
        return balance < minBalance * 1.1 // Within 10% of minimum
    }

    var accountAge: String {
        let components = Calendar.current.dateComponents([.year, .month], from: openedDate, to: Date())
        if let years = components.year, years > 0 {
            return "\(years) year\(years == 1 ? "" : "s")"
        } else if let months = components.month, months > 0 {
            return "\(months) month\(months == 1 ? "" : "s")"
        }
        return "New"
    }
}

// MARK: - Helper Functions
extension Account {
    /// Generates a valid-looking IBAN for demo purposes
    static func generateIBAN(countryCode: String = "US") -> String {
        let checkDigits = String(format: "%02d", Int.random(in: 10...99))
        let bankCode = String(format: "%04d", Int.random(in: 1000...9999))
        let accountNumber = String(format: "%012d", Int.random(in: 100000000000...999999999999))
        return "\(countryCode)\(checkDigits)\(bankCode)\(accountNumber)"
    }

    /// Generates a routing number for US accounts
    static func generateRoutingNumber() -> String {
        String(format: "%09d", Int.random(in: 100000000...999999999))
    }

    /// Generates an account number
    static func generateAccountNumber() -> String {
        String(format: "%012d", Int.random(in: 100000000000...999999999999))
    }

    /// Generates a card number
    static func generateCardNumber() -> String {
        let first = "4532" // Visa prefix
        let middle = String(format: "%08d", Int.random(in: 10000000...99999999))
        let last = String(format: "%04d", Int.random(in: 1000...9999))
        return "\(first)\(middle)\(last)"
    }
}

// MARK: - Sample Data
extension Account {
    /// Sample checking account
    static let sampleChecking = Account(
        id: UUID(),
        userId: User.sampleRetail.id,
        accountNumber: generateAccountNumber(),
        iban: generateIBAN(),
        swiftCode: "NEXUUS33XXX",
        accountType: .checking,
        accountName: "Primary Checking",
        balance: 5847.32,
        availableBalance: 5847.32,
        currency: .usd,
        status: .active,
        interestRate: 0.01,
        openedDate: Calendar.current.date(byAdding: .year, value: -2, to: Date())!,
        lastActivityDate: Date(),
        features: .standardChecking,
        minimumBalance: 100,
        overdraftLimit: 500,
        cardNumber: generateCardNumber(),
        routingNumber: generateRoutingNumber()
    )

    /// Sample savings account
    static let sampleSavings = Account(
        id: UUID(),
        userId: User.sampleRetail.id,
        accountNumber: generateAccountNumber(),
        iban: generateIBAN(),
        swiftCode: "NEXUUS33XXX",
        accountType: .savings,
        accountName: "High-Yield Savings",
        balance: 24500.00,
        availableBalance: 24500.00,
        currency: .usd,
        status: .active,
        interestRate: 3.5,
        openedDate: Calendar.current.date(byAdding: .month, value: -8, to: Date())!,
        lastActivityDate: Calendar.current.date(byAdding: .day, value: -3, to: Date())!,
        features: .premiumSavings,
        minimumBalance: 1000,
        overdraftLimit: nil,
        cardNumber: nil,
        routingNumber: generateRoutingNumber()
    )

    /// Sample investment account
    static let sampleInvestment = Account(
        id: UUID(),
        userId: User.sampleWealth.id,
        accountNumber: generateAccountNumber(),
        iban: generateIBAN(),
        swiftCode: "NEXUUS33XXX",
        accountType: .investment,
        accountName: "Wealth Portfolio",
        balance: 487600.00,
        availableBalance: 450000.00,
        currency: .usd,
        status: .active,
        interestRate: nil,
        openedDate: Calendar.current.date(byAdding: .year, value: -5, to: Date())!,
        lastActivityDate: Date(),
        features: .investmentAccount,
        minimumBalance: 25000,
        overdraftLimit: nil,
        cardNumber: nil,
        routingNumber: nil
    )

    /// Sample credit card account
    static let sampleCredit = Account(
        id: UUID(),
        userId: User.sampleWealth.id,
        accountNumber: generateAccountNumber(),
        iban: nil,
        swiftCode: nil,
        accountType: .credit,
        accountName: "NexusBank Platinum Card",
        balance: -2350.67, // Negative balance = owed amount
        availableBalance: 22649.33, // Credit limit - balance
        currency: .usd,
        status: .active,
        interestRate: 18.99,
        openedDate: Calendar.current.date(byAdding: .year, value: -3, to: Date())!,
        lastActivityDate: Date(),
        features: AccountFeatures(
            overdraftProtection: false,
            interestBearing: false,
            rewardsEnabled: true,
            internationalTransfers: true,
            atmWithdrawals: true,
            checkWriting: false
        ),
        minimumBalance: nil,
        overdraftLimit: 25000, // Credit limit
        cardNumber: generateCardNumber(),
        routingNumber: nil
    )

    /// Sample EUR savings account for private banking
    static let sampleEURAccount = Account(
        id: UUID(),
        userId: User.samplePrivate.id,
        accountNumber: generateAccountNumber(),
        iban: generateIBAN(countryCode: "GB"),
        swiftCode: "NEXUGB2LXXX",
        accountType: .savings,
        accountName: "EUR Reserve Account",
        balance: 125000.00,
        availableBalance: 125000.00,
        currency: .eur,
        status: .active,
        interestRate: 2.75,
        openedDate: Calendar.current.date(byAdding: .year, value: -7, to: Date())!,
        lastActivityDate: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
        features: .premiumSavings,
        minimumBalance: 10000,
        overdraftLimit: nil,
        cardNumber: nil,
        routingNumber: nil
    )

    /// Array of sample accounts for previews and testing
    static let sampleAccounts = [
        sampleChecking,
        sampleSavings,
        sampleInvestment,
        sampleCredit,
        sampleEURAccount
    ]
}
