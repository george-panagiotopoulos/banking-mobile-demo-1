//
//  DashboardView.swift
//  NexusBank
//
//  Main dashboard with account cards, quick actions, and recent transactions
//

import SwiftUI

struct DashboardView: View {
    @State private var showBalance = true
    @State private var selectedCard = 0
    @State private var showTransfer = false
    @State private var showNotifications = false
    @State private var showQRScanner = false
    @State private var showCards = false
    @State private var showGamification = false
    @State private var selectedTransaction: DashboardTransaction?

    var body: some View {
        NavigationView {
        ScrollView(showsIndicators: false) {
            VStack(spacing: NexusTheme.Spacing.lg) {
                // Header
                headerSection

                // Account Cards Carousel
                accountCardsSection

                // Quick Actions
                quickActionsSection

                // Recent Transactions
                recentTransactionsSection

                Spacer(minLength: 100) // Space for tab bar
            }
            .padding(.top, NexusTheme.Spacing.md)
        }
        .background(NexusTheme.Colors.primaryBackground)
        .navigationBarHidden(true)
        }
        .sheet(isPresented: $showTransfer) {
            TransferView()
        }
        .sheet(isPresented: $showNotifications) {
            NotificationCenterView()
        }
        .sheet(isPresented: $showGamification) {
            GamificationView()
        }
        .sheet(item: $selectedTransaction) { transaction in
            TransactionDetailSheet(transaction: transaction)
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,")
                    .font(NexusTheme.Typography.callout)
                    .foregroundColor(NexusTheme.Colors.textSecondary)

                Text("Alex Johnson")
                    .font(NexusTheme.Typography.title1)
                    .foregroundColor(.white)
                    .fontWeight(.bold)
            }

            Spacer()

            HStack(spacing: 12) {
                // Gamification button
                Button(action: { showGamification = true }) {
                    ZStack {
                        Circle()
                            .fill(NexusTheme.Colors.cardBackground)
                            .frame(width: 44, height: 44)

                        Image(systemName: "trophy.fill")
                            .foregroundColor(NexusTheme.Colors.neonPurple)
                            .font(.system(size: 18))
                    }
                    .neonGlow(color: NexusTheme.Colors.neonPurple, radius: 4)
                }

                // Notifications button
                Button(action: { showNotifications = true }) {
                    ZStack {
                        Circle()
                            .fill(NexusTheme.Colors.cardBackground)
                            .frame(width: 44, height: 44)

                        Image(systemName: "bell.badge.fill")
                            .foregroundColor(NexusTheme.Colors.neonCyan)
                            .font(.system(size: 20))
                    }
                    .neonGlow(color: NexusTheme.Colors.neonCyan, radius: 4)
                }
            }
        }
        .padding(.horizontal, NexusTheme.Spacing.lg)
    }

    // MARK: - Account Cards Section

    private var accountCardsSection: some View {
        VStack(alignment: .leading, spacing: NexusTheme.Spacing.md) {
            Text("Your Accounts")
                .font(NexusTheme.Typography.headline)
                .foregroundColor(.white)
                .padding(.horizontal, NexusTheme.Spacing.lg)

            TabView(selection: $selectedCard) {
                AccountCard(
                    cardType: "Nexus Prime",
                    balance: 45234.50,
                    cardNumber: "**** 8790",
                    gradient: NexusTheme.Colors.cyanPurpleGradient,
                    showBalance: $showBalance
                )
                .tag(0)

                AccountCard(
                    cardType: "Savings Account",
                    balance: 128500.00,
                    cardNumber: "**** 4521",
                    gradient: NexusTheme.Colors.greenCyanGradient,
                    showBalance: $showBalance
                )
                .tag(1)

                AccountCard(
                    cardType: "Investment Portfolio",
                    balance: 342100.75,
                    cardNumber: "**** 9012",
                    gradient: NexusTheme.Colors.purplePinkGradient,
                    showBalance: $showBalance
                )
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(height: 200)

            // Custom page indicator
            HStack(spacing: 8) {
                ForEach(0..<3) { index in
                    Circle()
                        .fill(index == selectedCard ? NexusTheme.Colors.neonCyan : Color.white.opacity(0.3))
                        .frame(width: 8, height: 8)
                        .animation(.spring(), value: selectedCard)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - Quick Actions Section

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: NexusTheme.Spacing.md) {
            Text("Quick Actions")
                .font(NexusTheme.Typography.headline)
                .foregroundColor(.white)
                .padding(.horizontal, NexusTheme.Spacing.lg)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: NexusTheme.Spacing.md) {
                    QuickActionButton(
                        icon: "arrow.up.circle.fill",
                        title: "Send",
                        color: NexusTheme.Colors.neonCyan,
                        action: { showTransfer = true }
                    )

                    QuickActionButton(
                        icon: "arrow.down.circle.fill",
                        title: "Request",
                        color: NexusTheme.Colors.neonGreen,
                        action: { showTransfer = true }
                    )

                    QuickActionButton(
                        icon: "qrcode",
                        title: "Scan QR",
                        color: NexusTheme.Colors.neonPurple,
                        action: { showQRScanner = true }
                    )

                    QuickActionButton(
                        icon: "creditcard.fill",
                        title: "Cards",
                        color: NexusTheme.Colors.neonPink,
                        action: { showCards = true }
                    )

                    QuickActionButton(
                        icon: "trophy.fill",
                        title: "Rewards",
                        color: NexusTheme.Colors.neonBlue,
                        action: { showGamification = true }
                    )
                }
                .padding(.horizontal, NexusTheme.Spacing.lg)
            }
        }
    }

    // MARK: - Recent Transactions Section

    private var recentTransactionsSection: some View {
        VStack(alignment: .leading, spacing: NexusTheme.Spacing.md) {
            HStack {
                Text("Recent Transactions")
                    .font(NexusTheme.Typography.headline)
                    .foregroundColor(.white)

                Spacer()

                NavigationLink(destination: TransactionsView()) {
                    Text("See All")
                        .font(NexusTheme.Typography.subheadline)
                        .foregroundColor(NexusTheme.Colors.neonCyan)
                }
            }
            .padding(.horizontal, NexusTheme.Spacing.lg)

            VStack(spacing: NexusTheme.Spacing.sm) {
                ForEach(DashboardTransaction.samples) { transaction in
                    Button(action: {
                        selectedTransaction = transaction
                    }) {
                        DashboardTransactionRow(
                            icon: transaction.icon,
                            title: transaction.title,
                            category: transaction.category,
                            date: transaction.date,
                            amount: transaction.amount,
                            iconColor: transaction.iconColor
                        )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, NexusTheme.Spacing.lg)
        }
    }
}

// MARK: - Account Card Component

struct AccountCard: View {
    let cardType: String
    let balance: Double
    let cardNumber: String
    let gradient: LinearGradient
    @Binding var showBalance: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: NexusTheme.Spacing.md) {
            HStack {
                Text(cardType)
                    .font(NexusTheme.Typography.callout)
                    .foregroundColor(.white.opacity(0.9))

                Spacer()

                Button(action: {
                    withAnimation {
                        showBalance.toggle()
                    }
                }) {
                    Image(systemName: showBalance ? "eye.fill" : "eye.slash.fill")
                        .foregroundColor(.white.opacity(0.8))
                }
            }

            Spacer()

            VStack(alignment: .leading, spacing: 4) {
                Text("Balance")
                    .font(NexusTheme.Typography.caption)
                    .foregroundColor(.white.opacity(0.7))

                if showBalance {
                    Text("$\(balance, specifier: "%.2f")")
                        .font(NexusTheme.Typography.title1)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                } else {
                    Text("••••••")
                        .font(NexusTheme.Typography.title1)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
            }

            HStack {
                Text(cardNumber)
                    .font(NexusTheme.Typography.subheadline)
                    .foregroundColor(.white.opacity(0.8))

                Spacer()

                Image(systemName: "wave.3.right")
                    .font(.system(size: 24))
                    .foregroundColor(.white.opacity(0.8))
            }
        }
        .padding(NexusTheme.Spacing.lg)
        .frame(height: 200)
        .background(gradient)
        .cornerRadius(NexusTheme.CornerRadius.xlarge)
        .overlay(
            RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.xlarge)
                .stroke(Color.white.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
        .padding(.horizontal, NexusTheme.Spacing.lg)
    }
}

// MARK: - Quick Action Button Component

struct QuickActionButton: View {
    let icon: String
    let title: String
    let color: Color
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            VStack(spacing: NexusTheme.Spacing.sm) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 60, height: 60)

                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(color)
                }
                .neonGlow(color: color, radius: 6)

                Text(title)
                    .font(NexusTheme.Typography.caption)
                    .foregroundColor(NexusTheme.Colors.textSecondary)
            }
            .frame(width: 80)
        }
    }
}

// MARK: - Dashboard Transaction Row Component

struct DashboardTransactionRow: View {
    let icon: String
    let title: String
    let category: String
    let date: String
    let amount: Double
    let iconColor: Color

    var body: some View {
        HStack(spacing: NexusTheme.Spacing.md) {
            ZStack {
                Circle()
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 48, height: 48)

                Image(systemName: icon)
                    .foregroundColor(iconColor)
                    .font(.system(size: 20))
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(NexusTheme.Typography.callout)
                    .foregroundColor(.white)

                HStack(spacing: 4) {
                    Text(category)
                        .font(NexusTheme.Typography.caption)
                        .foregroundColor(NexusTheme.Colors.textSecondary)

                    Text("•")
                        .font(NexusTheme.Typography.caption)
                        .foregroundColor(NexusTheme.Colors.textTertiary)

                    Text(date)
                        .font(NexusTheme.Typography.caption)
                        .foregroundColor(NexusTheme.Colors.textTertiary)
                }
            }

            Spacer()

            Text(amount >= 0 ? "+$\(amount, specifier: "%.2f")" : "-$\(abs(amount), specifier: "%.2f")")
                .font(NexusTheme.Typography.callout)
                .fontWeight(.semibold)
                .foregroundColor(amount >= 0 ? NexusTheme.Colors.neonGreen : .white)
        }
        .padding(NexusTheme.Spacing.md)
        .glassmorphicCard()
    }
}

// MARK: - Dashboard Transaction Model

struct DashboardTransaction: Identifiable {
    let id = UUID()
    let icon: String
    let title: String
    let category: String
    let date: String
    let amount: Double
    let iconColor: Color
    let merchant: String
    let cardUsed: String
    let reference: String

    static let samples: [DashboardTransaction] = [
        DashboardTransaction(
            icon: "cart.fill",
            title: "Amazon Purchase",
            category: "Shopping",
            date: "Today, 2:30 PM",
            amount: -127.50,
            iconColor: NexusTheme.Colors.neonPurple,
            merchant: "Amazon.com",
            cardUsed: "Nexus Prime •••• 8790",
            reference: "TXN-2024-001234"
        ),
        DashboardTransaction(
            icon: "dollarsign.circle.fill",
            title: "Salary Deposit",
            category: "Income",
            date: "Yesterday",
            amount: 5250.00,
            iconColor: NexusTheme.Colors.neonGreen,
            merchant: "Employer Inc.",
            cardUsed: "Direct Deposit",
            reference: "TXN-2024-001233"
        ),
        DashboardTransaction(
            icon: "fork.knife",
            title: "Restaurant",
            category: "Food & Dining",
            date: "Dec 10",
            amount: -84.20,
            iconColor: NexusTheme.Colors.neonCyan,
            merchant: "The Italian Place",
            cardUsed: "Nexus Prime •••• 8790",
            reference: "TXN-2024-001232"
        ),
        DashboardTransaction(
            icon: "fuelpump.fill",
            title: "Gas Station",
            category: "Transportation",
            date: "Dec 10",
            amount: -52.00,
            iconColor: NexusTheme.Colors.neonPink,
            merchant: "Shell Station",
            cardUsed: "Nexus Prime •••• 8790",
            reference: "TXN-2024-001231"
        ),
        DashboardTransaction(
            icon: "bag.fill",
            title: "Online Shopping",
            category: "Shopping",
            date: "Dec 9",
            amount: -245.80,
            iconColor: NexusTheme.Colors.neonPurple,
            merchant: "Apple Store",
            cardUsed: "Nexus Prime •••• 8790",
            reference: "TXN-2024-001230"
        )
    ]
}

// MARK: - Transaction Detail Sheet

struct TransactionDetailSheet: View {
    let transaction: DashboardTransaction
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ZStack {
                NexusTheme.Colors.primaryBackground
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Transaction Icon & Amount
                        VStack(spacing: 16) {
                            ZStack {
                                Circle()
                                    .fill(transaction.iconColor.opacity(0.2))
                                    .frame(width: 80, height: 80)

                                Image(systemName: transaction.icon)
                                    .font(.system(size: 36))
                                    .foregroundColor(transaction.iconColor)
                            }

                            Text(transaction.amount >= 0 ? "+$\(transaction.amount, specifier: "%.2f")" : "-$\(abs(transaction.amount), specifier: "%.2f")")
                                .font(.system(size: 36, weight: .bold))
                                .foregroundColor(transaction.amount >= 0 ? NexusTheme.Colors.neonGreen : .white)

                            Text(transaction.title)
                                .font(.title3)
                                .foregroundColor(.white)
                        }
                        .padding(.top, 20)

                        // Details Card
                        VStack(spacing: 0) {
                            DetailRow(label: "Merchant", value: transaction.merchant)
                            Divider().background(Color.white.opacity(0.1))
                            DetailRow(label: "Category", value: transaction.category)
                            Divider().background(Color.white.opacity(0.1))
                            DetailRow(label: "Date", value: transaction.date)
                            Divider().background(Color.white.opacity(0.1))
                            DetailRow(label: "Card Used", value: transaction.cardUsed)
                            Divider().background(Color.white.opacity(0.1))
                            DetailRow(label: "Reference", value: transaction.reference)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.white.opacity(0.05))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.white.opacity(0.1), lineWidth: 1)
                        )
                        .padding(.horizontal)

                        // Action Buttons
                        VStack(spacing: 12) {
                            Button(action: {}) {
                                HStack {
                                    Image(systemName: "doc.on.doc")
                                    Text("Copy Reference")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(NexusTheme.Colors.cardBackground)
                                .cornerRadius(12)
                                .foregroundColor(.white)
                            }

                            Button(action: {}) {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle")
                                    Text("Report Issue")
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.red.opacity(0.2))
                                .cornerRadius(12)
                                .foregroundColor(.red)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("Transaction Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(NexusTheme.Colors.neonCyan)
                }
            }
        }
    }
}

struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .foregroundColor(.white)
        }
        .padding()
    }
}

#Preview {
    DashboardView()
}
