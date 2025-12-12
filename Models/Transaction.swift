//
//  Transaction.swift
//  NexusBank
//
//  Created on 2025-12-12.
//  Copyright © 2025 NexusBank. All rights reserved.
//

import Foundation
import SwiftUI

/// Transaction category for classification
enum TransactionCategory: String, Codable, CaseIterable {
    case groceries = "Groceries"
    case dining = "Dining & Restaurants"
    case transportation = "Transportation"
    case entertainment = "Entertainment"
    case shopping = "Shopping"
    case utilities = "Utilities"
    case healthcare = "Healthcare"
    case travel = "Travel"
    case education = "Education"
    case investment = "Investment"
    case transfer = "Transfer"
    case salary = "Salary"
    case refund = "Refund"
    case fees = "Fees & Charges"
    case insurance = "Insurance"
    case other = "Other"

    var icon: String {
        switch self {
        case .groceries: return "cart"
        case .dining: return "fork.knife"
        case .transportation: return "car"
        case .entertainment: return "tv"
        case .shopping: return "bag"
        case .utilities: return "bolt"
        case .healthcare: return "cross.case"
        case .travel: return "airplane"
        case .education: return "book"
        case .investment: return "chart.line.uptrend.xyaxis"
        case .transfer: return "arrow.left.arrow.right"
        case .salary: return "dollarsign.circle"
        case .refund: return "arrow.uturn.backward"
        case .fees: return "creditcard"
        case .insurance: return "shield"
        case .other: return "ellipsis.circle"
        }
    }

    var color: Color {
        switch self {
        case .groceries: return .green
        case .dining: return .orange
        case .transportation: return .blue
        case .entertainment: return .purple
        case .shopping: return .pink
        case .utilities: return .yellow
        case .healthcare: return .red
        case .travel: return .cyan
        case .education: return .indigo
        case .investment: return .mint
        case .transfer: return .gray
        case .salary: return .green
        case .refund: return .teal
        case .fees: return .red
        case .insurance: return .blue
        case .other: return .gray
        }
    }
}

/// Transaction type (debit/credit)
enum TransactionType: String, Codable {
    case debit = "Debit"
    case credit = "Credit"

    var sign: String {
        switch self {
        case .debit: return "-"
        case .credit: return "+"
        }
    }

    var color: Color {
        switch self {
        case .debit: return .red
        case .credit: return .green
        }
    }
}

/// Transaction status
enum TransactionStatus: String, Codable {
    case pending = "Pending"
    case completed = "Completed"
    case failed = "Failed"
    case cancelled = "Cancelled"
    case refunded = "Refunded"

    var color: Color {
        switch self {
        case .pending: return .orange
        case .completed: return .green
        case .failed: return .red
        case .cancelled: return .gray
        case .refunded: return .blue
        }
    }

    var icon: String {
        switch self {
        case .pending: return "clock"
        case .completed: return "checkmark.circle"
        case .failed: return "xmark.circle"
        case .cancelled: return "slash.circle"
        case .refunded: return "arrow.uturn.backward.circle"
        }
    }
}

/// Transaction method/channel
enum TransactionMethod: String, Codable {
    case card = "Card"
    case bankTransfer = "Bank Transfer"
    case wire = "Wire Transfer"
    case ach = "ACH"
    case check = "Check"
    case cash = "Cash"
    case mobile = "Mobile Payment"
    case online = "Online"

    var icon: String {
        switch self {
        case .card: return "creditcard"
        case .bankTransfer: return "building.columns"
        case .wire: return "arrow.left.arrow.right"
        case .ach: return "arrow.right.circle"
        case .check: return "doc.text"
        case .cash: return "banknote"
        case .mobile: return "iphone"
        case .online: return "globe"
        }
    }
}

/// Merchant information
struct Merchant: Codable, Equatable {
    var name: String
    var category: TransactionCategory
    var location: String?
    var logoURL: String?
    var merchantId: String?
}

/// Transaction location data
struct TransactionLocation: Codable, Equatable {
    var city: String
    var state: String?
    var country: String
    var latitude: Double?
    var longitude: Double?

    var formattedLocation: String {
        if let state = state {
            return "\(city), \(state), \(country)"
        }
        return "\(city), \(country)"
    }
}

/// Transaction metadata and details
struct TransactionMetadata: Codable, Equatable {
    var notes: String?
    var tags: [String]?
    var receiptURL: String?
    var rewardsPoints: Int?
    var exchangeRate: Decimal?
    var originalAmount: Decimal?
    var originalCurrency: Currency?
    var isRecurring: Bool
    var recurringInterval: String? // e.g., "monthly", "weekly"
}

/// Represents a financial transaction
struct Transaction: Identifiable, Codable, Equatable {
    let id: UUID
    var accountId: UUID
    var userId: UUID
    var amount: Decimal
    var currency: Currency
    var type: TransactionType
    var status: TransactionStatus
    var category: TransactionCategory
    var merchant: Merchant
    var transactionDate: Date
    var postedDate: Date?
    var description: String
    var method: TransactionMethod
    var referenceNumber: String
    var location: TransactionLocation?
    var metadata: TransactionMetadata?
    var balance: Decimal? // Account balance after transaction

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: abs(self.amount) as NSDecimalNumber) ?? "0.00"
        return "\(type.sign)\(currency.symbol)\(amount)"
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: transactionDate)
    }

    var formattedShortDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM d"
        return formatter.string(from: transactionDate)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(transactionDate)
    }

    var isThisWeek: Bool {
        Calendar.current.isDate(transactionDate, equalTo: Date(), toGranularity: .weekOfYear)
    }

    var isThisMonth: Bool {
        Calendar.current.isDate(transactionDate, equalTo: Date(), toGranularity: .month)
    }

    var isPending: Bool {
        status == .pending
    }

    var displayColor: Color {
        if status == .failed || status == .cancelled {
            return .gray
        }
        return type.color
    }
}

// MARK: - Transaction Grouping
extension Transaction {
    /// Groups transactions by date for display
    static func groupByDate(_ transactions: [Transaction]) -> [(String, [Transaction])] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: transactions) { transaction -> Date in
            calendar.startOfDay(for: transaction.transactionDate)
        }

        return grouped.map { (date, transactions) in
            let formatter = DateFormatter()
            if calendar.isDateInToday(date) {
                return ("Today", transactions.sorted { $0.transactionDate > $1.transactionDate })
            } else if calendar.isDateInYesterday(date) {
                return ("Yesterday", transactions.sorted { $0.transactionDate > $1.transactionDate })
            } else if calendar.isDate(date, equalTo: Date(), toGranularity: .weekOfYear) {
                formatter.dateFormat = "EEEE"
                return (formatter.string(from: date), transactions.sorted { $0.transactionDate > $1.transactionDate })
            } else {
                formatter.dateStyle = .medium
                return (formatter.string(from: date), transactions.sorted { $0.transactionDate > $1.transactionDate })
            }
        }.sorted { $0.1.first?.transactionDate ?? Date() > $1.1.first?.transactionDate ?? Date() }
    }

    /// Groups transactions by category for analytics
    static func groupByCategory(_ transactions: [Transaction]) -> [(TransactionCategory, [Transaction])] {
        let grouped = Dictionary(grouping: transactions) { $0.category }
        return grouped.map { ($0.key, $0.value) }
            .sorted { $0.1.reduce(Decimal.zero) { $0 + abs($1.amount) } > $1.1.reduce(Decimal.zero) { $0 + abs($1.amount) } }
    }
}

// MARK: - Sample Data
extension Transaction {
    /// Sample grocery purchase
    static let sampleGrocery = Transaction(
        id: UUID(),
        accountId: Account.sampleChecking.id,
        userId: User.sampleRetail.id,
        amount: -127.43,
        currency: .usd,
        type: .debit,
        status: .completed,
        category: .groceries,
        merchant: Merchant(
            name: "Whole Foods Market",
            category: .groceries,
            location: "New York, NY",
            logoURL: nil,
            merchantId: "WFM-001"
        ),
        transactionDate: Date(),
        postedDate: Date(),
        description: "Grocery shopping",
        method: .card,
        referenceNumber: "TXN-\(UUID().uuidString.prefix(12))",
        location: TransactionLocation(
            city: "New York",
            state: "NY",
            country: "United States",
            latitude: 40.7128,
            longitude: -74.0060
        ),
        metadata: TransactionMetadata(
            notes: nil,
            tags: ["groceries", "weekly"],
            receiptURL: nil,
            rewardsPoints: 127,
            exchangeRate: nil,
            originalAmount: nil,
            originalCurrency: nil,
            isRecurring: false,
            recurringInterval: nil
        ),
        balance: 5847.32
    )

    /// Sample salary deposit
    static let sampleSalary = Transaction(
        id: UUID(),
        accountId: Account.sampleChecking.id,
        userId: User.sampleRetail.id,
        amount: 4500.00,
        currency: .usd,
        type: .credit,
        status: .completed,
        category: .salary,
        merchant: Merchant(
            name: "TechCorp Inc.",
            category: .salary,
            location: nil,
            logoURL: nil,
            merchantId: "EMP-001"
        ),
        transactionDate: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
        postedDate: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
        description: "Salary deposit - November",
        method: .ach,
        referenceNumber: "TXN-\(UUID().uuidString.prefix(12))",
        location: nil,
        metadata: TransactionMetadata(
            notes: "Bi-weekly payroll",
            tags: ["salary", "income"],
            receiptURL: nil,
            rewardsPoints: nil,
            exchangeRate: nil,
            originalAmount: nil,
            originalCurrency: nil,
            isRecurring: true,
            recurringInterval: "bi-weekly"
        ),
        balance: 5974.75
    )

    /// Sample restaurant transaction
    static let sampleDining = Transaction(
        id: UUID(),
        accountId: Account.sampleChecking.id,
        userId: User.sampleRetail.id,
        amount: -85.67,
        currency: .usd,
        type: .debit,
        status: .completed,
        category: .dining,
        merchant: Merchant(
            name: "The Olive Garden",
            category: .dining,
            location: "Manhattan, NY",
            logoURL: nil,
            merchantId: "REST-042"
        ),
        transactionDate: Calendar.current.date(byAdding: .day, value: -1, to: Date())!,
        postedDate: Date(),
        description: "Dinner with friends",
        method: .card,
        referenceNumber: "TXN-\(UUID().uuidString.prefix(12))",
        location: TransactionLocation(
            city: "New York",
            state: "NY",
            country: "United States",
            latitude: 40.7589,
            longitude: -73.9851
        ),
        metadata: TransactionMetadata(
            notes: "Dinner for 4",
            tags: ["dining", "social"],
            receiptURL: nil,
            rewardsPoints: 85,
            exchangeRate: nil,
            originalAmount: nil,
            originalCurrency: nil,
            isRecurring: false,
            recurringInterval: nil
        ),
        balance: 5889.08
    )

    /// Sample pending transaction
    static let samplePending = Transaction(
        id: UUID(),
        accountId: Account.sampleChecking.id,
        userId: User.sampleRetail.id,
        amount: -45.99,
        currency: .usd,
        type: .debit,
        status: .pending,
        category: .shopping,
        merchant: Merchant(
            name: "Amazon.com",
            category: .shopping,
            location: nil,
            logoURL: nil,
            merchantId: "AMZN-001"
        ),
        transactionDate: Date(),
        postedDate: nil,
        description: "Online purchase",
        method: .online,
        referenceNumber: "TXN-\(UUID().uuidString.prefix(12))",
        location: nil,
        metadata: TransactionMetadata(
            notes: "Books and supplies",
            tags: ["shopping", "online"],
            receiptURL: nil,
            rewardsPoints: nil,
            exchangeRate: nil,
            originalAmount: nil,
            originalCurrency: nil,
            isRecurring: false,
            recurringInterval: nil
        ),
        balance: nil
    )

    /// Sample international transaction
    static let sampleInternational = Transaction(
        id: UUID(),
        accountId: Account.sampleCredit.id,
        userId: User.sampleWealth.id,
        amount: -250.00,
        currency: .usd,
        type: .debit,
        status: .completed,
        category: .travel,
        merchant: Merchant(
            name: "Hotel Le Grand Paris",
            category: .travel,
            location: "Paris, France",
            logoURL: nil,
            merchantId: "HTL-FR-042"
        ),
        transactionDate: Calendar.current.date(byAdding: .day, value: -5, to: Date())!,
        postedDate: Calendar.current.date(byAdding: .day, value: -4, to: Date())!,
        description: "Hotel accommodation",
        method: .card,
        referenceNumber: "TXN-\(UUID().uuidString.prefix(12))",
        location: TransactionLocation(
            city: "Paris",
            state: nil,
            country: "France",
            latitude: 48.8566,
            longitude: 2.3522
        ),
        metadata: TransactionMetadata(
            notes: "2-night stay",
            tags: ["travel", "business"],
            receiptURL: nil,
            rewardsPoints: 500,
            exchangeRate: 0.92,
            originalAmount: 230.00,
            originalCurrency: .eur,
            isRecurring: false,
            recurringInterval: nil
        ),
        balance: nil
    )

    /// Sample utility payment
    static let sampleUtility = Transaction(
        id: UUID(),
        accountId: Account.sampleChecking.id,
        userId: User.sampleRetail.id,
        amount: -145.30,
        currency: .usd,
        type: .debit,
        status: .completed,
        category: .utilities,
        merchant: Merchant(
            name: "ConEdison",
            category: .utilities,
            location: nil,
            logoURL: nil,
            merchantId: "UTIL-CE-001"
        ),
        transactionDate: Calendar.current.date(byAdding: .day, value: -7, to: Date())!,
        postedDate: Calendar.current.date(byAdding: .day, value: -7, to: Date())!,
        description: "Electric bill - November",
        method: .online,
        referenceNumber: "TXN-\(UUID().uuidString.prefix(12))",
        location: nil,
        metadata: TransactionMetadata(
            notes: "Monthly utility payment",
            tags: ["utilities", "bills"],
            receiptURL: nil,
            rewardsPoints: nil,
            exchangeRate: nil,
            originalAmount: nil,
            originalCurrency: nil,
            isRecurring: true,
            recurringInterval: "monthly"
        ),
        balance: 5743.78
    )

    /// Array of sample transactions for previews and testing
    static let sampleTransactions = [
        sampleGrocery,
        samplePending,
        sampleDining,
        sampleSalary,
        sampleInternational,
        sampleUtility
    ]
}
