//
//  TransactionsView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct SimpleTransaction: Identifiable {
    let id = UUID()
    let title: String
    let category: SimpleTransactionCategory
    let amount: Double
    let date: Date
    let merchant: String
    let isRecurring: Bool
}

enum SimpleTransactionCategory: String, CaseIterable {
    case all = "All"
    case shopping = "Shopping"
    case food = "Food & Dining"
    case transport = "Transport"
    case entertainment = "Entertainment"
    case utilities = "Utilities"
    case income = "Income"
    case transfer = "Transfer"
    case investment = "Investment"

    var icon: String {
        switch self {
        case .all: return "circle.grid.2x2"
        case .shopping: return "bag.fill"
        case .food: return "fork.knife"
        case .transport: return "car.fill"
        case .entertainment: return "film.fill"
        case .utilities: return "bolt.fill"
        case .income: return "arrow.down.circle.fill"
        case .transfer: return "arrow.left.arrow.right"
        case .investment: return "chart.line.uptrend.xyaxis"
        }
    }

    var color: Color {
        switch self {
        case .all: return .cyan
        case .shopping: return .purple
        case .food: return .orange
        case .transport: return .blue
        case .entertainment: return .pink
        case .utilities: return .yellow
        case .income: return .green
        case .transfer: return .cyan
        case .investment: return .indigo
        }
    }
}

struct TransactionsView: View {
    @State private var searchText = ""
    @State private var selectedCategory: SimpleTransactionCategory = .all
    @State private var showFilterSheet = false
    @State private var transactions: [SimpleTransaction] = [
        SimpleTransaction(title: "Salary Deposit", category: .income, amount: 5000.00, date: Date().addingTimeInterval(-86400 * 1), merchant: "Acme Corp", isRecurring: true),
        SimpleTransaction(title: "Tesla Supercharger", category: .transport, amount: -45.30, date: Date().addingTimeInterval(-86400 * 2), merchant: "Tesla", isRecurring: false),
        SimpleTransaction(title: "Whole Foods Market", category: .food, amount: -127.89, date: Date().addingTimeInterval(-86400 * 2), merchant: "Whole Foods", isRecurring: false),
        SimpleTransaction(title: "Netflix Subscription", category: .entertainment, amount: -15.99, date: Date().addingTimeInterval(-86400 * 3), merchant: "Netflix", isRecurring: true),
        SimpleTransaction(title: "Apple Store", category: .shopping, amount: -1299.00, date: Date().addingTimeInterval(-86400 * 4), merchant: "Apple", isRecurring: false),
        SimpleTransaction(title: "Electric Bill", category: .utilities, amount: -156.78, date: Date().addingTimeInterval(-86400 * 5), merchant: "PG&E", isRecurring: true),
        SimpleTransaction(title: "Uber Ride", category: .transport, amount: -23.45, date: Date().addingTimeInterval(-86400 * 6), merchant: "Uber", isRecurring: false),
        SimpleTransaction(title: "Starbucks", category: .food, amount: -8.75, date: Date().addingTimeInterval(-86400 * 7), merchant: "Starbucks", isRecurring: false),
        SimpleTransaction(title: "ETF Purchase", category: .investment, amount: -500.00, date: Date().addingTimeInterval(-86400 * 8), merchant: "Vanguard", isRecurring: false),
        SimpleTransaction(title: "Amazon Prime", category: .shopping, amount: -14.99, date: Date().addingTimeInterval(-86400 * 9), merchant: "Amazon", isRecurring: true),
        SimpleTransaction(title: "Spotify Premium", category: .entertainment, amount: -9.99, date: Date().addingTimeInterval(-86400 * 10), merchant: "Spotify", isRecurring: true),
        SimpleTransaction(title: "Transfer to Savings", category: .transfer, amount: -1000.00, date: Date().addingTimeInterval(-86400 * 11), merchant: "NexusBank", isRecurring: true),
        SimpleTransaction(title: "Freelance Payment", category: .income, amount: 1500.00, date: Date().addingTimeInterval(-86400 * 12), merchant: "Client LLC", isRecurring: false),
        SimpleTransaction(title: "Target", category: .shopping, amount: -89.43, date: Date().addingTimeInterval(-86400 * 13), merchant: "Target", isRecurring: false),
        SimpleTransaction(title: "Chipotle", category: .food, amount: -14.25, date: Date().addingTimeInterval(-86400 * 14), merchant: "Chipotle", isRecurring: false)
    ]

    var filteredTransactions: [SimpleTransaction] {
        transactions.filter { transaction in
            let matchesSearch = searchText.isEmpty ||
                transaction.title.localizedCaseInsensitiveContains(searchText) ||
                transaction.merchant.localizedCaseInsensitiveContains(searchText)
            let matchesCategory = selectedCategory == .all || transaction.category == selectedCategory
            return matchesSearch && matchesCategory
        }
    }

    var groupedTransactions: [(String, [SimpleTransaction])] {
        let grouped = Dictionary(grouping: filteredTransactions) { transaction in
            formatDate(transaction.date)
        }
        return grouped.sorted { $0.key > $1.key }
    }

    var body: some View {
        ZStack {
            // Sci-fi background
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.05, green: 0.05, blue: 0.15),
                    Color(red: 0.1, green: 0.05, blue: 0.2)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                VStack(spacing: 16) {
                    Text("Transactions")
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.cyan, .blue],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.cyan)
                        TextField("Search transactions...", text: $searchText)
                            .foregroundColor(.white)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                            )
                    )

                    // Category filters
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(SimpleTransactionCategory.allCases, id: \.self) { category in
                                CategoryChip(
                                    category: category,
                                    isSelected: selectedCategory == category
                                ) {
                                    withAnimation(.spring(response: 0.3)) {
                                        selectedCategory = category
                                    }
                                }
                            }
                        }
                    }
                }
                .padding()

                // Transaction list
                ScrollView {
                    LazyVStack(spacing: 20, pinnedViews: [.sectionHeaders]) {
                        ForEach(groupedTransactions, id: \.0) { dateString, transactions in
                            Section {
                                ForEach(transactions) { transaction in
                                    SimpleTransactionRow(transaction: transaction)
                                }
                            } header: {
                                Text(dateString)
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.cyan)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.horizontal)
                                    .padding(.vertical, 8)
                                    .background(
                                        Color(red: 0.05, green: 0.05, blue: 0.15)
                                    )
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 100)
                }
            }
        }
    }

    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "MMMM d, yyyy"
            return formatter.string(from: date)
        }
    }
}

struct CategoryChip: View {
    let category: SimpleTransactionCategory
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                    .font(.system(size: 12))
                Text(category.rawValue)
                    .font(.system(size: 14, weight: .semibold))
            }
            .foregroundColor(isSelected ? .black : category.color)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? category.color : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(category.color.opacity(0.5), lineWidth: 1)
                    )
            )
        }
    }
}

struct SimpleTransactionRow: View {
    let transaction: SimpleTransaction

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(transaction.category.color.opacity(0.2))
                    .frame(width: 48, height: 48)

                Image(systemName: transaction.category.icon)
                    .font(.system(size: 20))
                    .foregroundColor(transaction.category.color)
            }

            // Transaction info
            VStack(alignment: .leading, spacing: 4) {
                Text(transaction.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    Text(transaction.merchant)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)

                    if transaction.isRecurring {
                        HStack(spacing: 4) {
                            Image(systemName: "repeat")
                                .font(.system(size: 10))
                            Text("Recurring")
                                .font(.system(size: 10, weight: .medium))
                        }
                        .foregroundColor(.cyan)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(Color.cyan.opacity(0.2))
                        )
                    }
                }
            }

            Spacer()

            // Amount
            Text(transaction.amount >= 0 ? "+$\(transaction.amount, specifier: "%.2f")" : "-$\(abs(transaction.amount), specifier: "%.2f")")
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundColor(transaction.amount >= 0 ? .green : .white)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(transaction.category.color.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: transaction.category.color.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    TransactionsView()
}
