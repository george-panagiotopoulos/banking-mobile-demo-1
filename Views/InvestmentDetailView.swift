//
//  InvestmentDetailView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI

struct InvestmentDetailView: View {
    @Environment(\.dismiss) var dismiss
    let investment: WealthInvestment
    @State private var selectedTimeRange: WealthViewModel.TimeRange = .oneMonth
    @State private var showTradeSheet = false
    @State private var tradeAction: TradeAction = .buy

    enum TradeAction: String, CaseIterable {
        case buy = "Buy"
        case sell = "Sell"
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

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Button(action: { dismiss() }) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundColor(.cyan)
                                .padding(12)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.05))
                                )
                        }

                        Spacer()

                        VStack(spacing: 4) {
                            Text(investment.symbol)
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                            Text(investment.name)
                                .font(.system(size: 12))
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "star")
                                .font(.system(size: 20))
                                .foregroundColor(.cyan)
                                .padding(12)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.05))
                                )
                        }
                    }
                    .padding(.horizontal)

                    // Price card
                    PriceCard(investment: investment)
                        .padding(.horizontal)

                    // Time range selector
                    TimeRangeSelector(selectedRange: $selectedTimeRange)
                        .padding(.horizontal)

                    // Price chart
                    PriceChartView(investment: investment, timeRange: selectedTimeRange)
                        .frame(height: 300)
                        .padding(.horizontal)

                    // Stats grid
                    StatsGrid(investment: investment)
                        .padding(.horizontal)

                    // Holdings info
                    HoldingsCard(investment: investment)
                        .padding(.horizontal)

                    // About section
                    AboutSection(investment: investment)
                        .padding(.horizontal)

                    // Trade buttons
                    HStack(spacing: 16) {
                        Button(action: {
                            tradeAction = .sell
                            showTradeSheet = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.down.circle.fill")
                                    .font(.system(size: 20))
                                Text("Sell")
                                    .font(.system(size: 18, weight: .bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.red.opacity(0.2))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke(Color.red, lineWidth: 2)
                                    )
                            )
                        }

                        Button(action: {
                            tradeAction = .buy
                            showTradeSheet = true
                        }) {
                            HStack {
                                Image(systemName: "arrow.up.circle.fill")
                                    .font(.system(size: 20))
                                Text("Buy")
                                    .font(.system(size: 18, weight: .bold))
                            }
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(
                                        LinearGradient(
                                            colors: [.cyan, .blue],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                            )
                            .shadow(color: .cyan.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 40)
                }
                .padding(.top)
            }
        }
        .sheet(isPresented: $showTradeSheet) {
            TradeSheet(investment: investment, action: tradeAction)
        }
    }
}

struct PriceCard: View {
    let investment: WealthInvestment

    var body: some View {
        VStack(spacing: 16) {
            Text("$\(investment.currentPrice, specifier: "%.2f")")
                .font(.system(size: 48, weight: .bold, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.cyan, .blue],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            HStack(spacing: 16) {
                HStack(spacing: 4) {
                    Image(systemName: investment.isGaining ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 14))
                    Text("$\(abs(investment.gain), specifier: "%.2f")")
                        .font(.system(size: 16, weight: .semibold))
                    Text("(\(investment.gainPercent, specifier: "%.2f")%)")
                        .font(.system(size: 14))
                }
                .foregroundColor(investment.isGaining ? .green : .red)

                Text("Since Purchase")
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(investment.type.color.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: investment.type.color.opacity(0.2), radius: 20, x: 0, y: 10)
    }
}

struct PriceChartView: View {
    let investment: WealthInvestment
    let timeRange: WealthViewModel.TimeRange

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Price History")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)

            GeometryReader { geometry in
                ZStack {
                    // Grid
                    Path { path in
                        let step = geometry.size.height / 4
                        for i in 0...4 {
                            let y = CGFloat(i) * step
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                        }
                    }
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)

                    // Price line
                    ChartPath(
                        data: investment.historicalPrices,
                        geometry: geometry
                    )
                    .stroke(
                        LinearGradient(
                            colors: [investment.type.color, investment.type.color.opacity(0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 3
                    )

                    // Fill gradient
                    ChartPath(
                        data: investment.historicalPrices,
                        geometry: geometry,
                        closed: true
                    )
                    .fill(
                        LinearGradient(
                            colors: [
                                investment.type.color.opacity(0.3),
                                investment.type.color.opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    // Price points
                    ForEach(Array(investment.historicalPrices.enumerated()), id: \.offset) { index, price in
                        if index % (investment.historicalPrices.count / 5) == 0 {
                            let minValue = investment.historicalPrices.min() ?? 0
                            let maxValue = investment.historicalPrices.max() ?? 1
                            let range = maxValue - minValue
                            let stepX = geometry.size.width / CGFloat(investment.historicalPrices.count - 1)
                            let normalizedValue = range > 0 ? (price - minValue) / range : 0.5
                            let x = CGFloat(index) * stepX
                            let y = geometry.size.height - (CGFloat(normalizedValue) * geometry.size.height)

                            Circle()
                                .fill(investment.type.color)
                                .frame(width: 8, height: 8)
                                .position(x: x, y: y)
                                .shadow(color: investment.type.color.opacity(0.5), radius: 5)
                        }
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(investment.type.color.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct StatsGrid: View {
    let investment: WealthInvestment

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            InvestmentStatCard(title: "Shares Owned", value: String(format: "%.2f", investment.shares), color: .cyan)
            InvestmentStatCard(title: "Total Value", value: String(format: "$%.2f", investment.value), color: .blue)
            InvestmentStatCard(title: "Avg. Cost", value: String(format: "$%.2f", investment.purchasePrice), color: .purple)
            InvestmentStatCard(title: "Current Price", value: String(format: "$%.2f", investment.currentPrice), color: .green)
        }
    }
}

struct InvestmentStatCard: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.system(size: 12))
                .foregroundColor(.gray)
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct HoldingsCard: View {
    let investment: WealthInvestment

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Your Holdings")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            VStack(spacing: 12) {
                HoldingRow(title: "Shares", value: String(format: "%.4f", investment.shares))
                Divider().background(Color.white.opacity(0.1))
                HoldingRow(title: "Total Investment", value: String(format: "$%.2f", investment.shares * investment.purchasePrice))
                Divider().background(Color.white.opacity(0.1))
                HoldingRow(title: "Current Value", value: String(format: "$%.2f", investment.value))
                Divider().background(Color.white.opacity(0.1))
                HoldingRow(
                    title: "Total Gain/Loss",
                    value: String(format: "$%.2f", investment.gain),
                    valueColor: investment.isGaining ? .green : .red
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.cyan.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct HoldingRow: View {
    let title: String
    let value: String
    var valueColor: Color = .white

    var body: some View {
        HStack {
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(valueColor)
        }
    }
}

struct AboutSection: View {
    let investment: WealthInvestment

    var aboutText: String {
        switch investment.type {
        case .stock:
            return "\(investment.name) is a publicly traded company listed on major stock exchanges. This stock represents ownership in the company and provides potential for capital appreciation and dividends."
        case .etf:
            return "\(investment.name) is an Exchange-Traded Fund that provides diversified exposure to a basket of securities. ETFs offer liquidity, low costs, and broad market access."
        case .crypto:
            return "\(investment.name) is a cryptocurrency that operates on blockchain technology. Cryptocurrencies are decentralized digital assets that can be used for transactions or as a store of value."
        case .bond:
            return "\(investment.name) is a bond fund that invests in fixed-income securities. Bonds provide regular income through interest payments and are generally considered lower risk than stocks."
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("About")
                .font(.system(size: 18, weight: .bold))
                .foregroundColor(.white)

            Text(aboutText)
                .font(.system(size: 14))
                .foregroundColor(.gray)
                .lineSpacing(4)

            HStack(spacing: 12) {
                Tag(text: investment.type.rawValue, color: investment.type.color)
                Tag(text: investment.isGaining ? "Gaining" : "Losing", color: investment.isGaining ? .green : .red)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.cyan.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct Tag: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(color)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                Capsule()
                    .fill(color.opacity(0.2))
            )
    }
}

struct TradeSheet: View {
    @Environment(\.dismiss) var dismiss
    let investment: WealthInvestment
    let action: InvestmentDetailView.TradeAction
    @State private var amount: String = ""
    @State private var shares: String = ""
    @State private var orderType: OrderType = .market
    @State private var isProcessing = false
    @State private var showSuccess = false

    enum OrderType: String, CaseIterable {
        case market = "Market"
        case limit = "Limit"

        var description: String {
            switch self {
            case .market: return "Execute at current market price"
            case .limit: return "Execute at specified price"
            }
        }
    }

    var estimatedTotal: Double {
        if let sharesValue = Double(shares) {
            return sharesValue * investment.currentPrice
        }
        return 0
    }

    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.15)
                .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header
                    HStack {
                        Text("\(action.rawValue) \(investment.symbol)")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)

                        Spacer()

                        Button(action: { dismiss() }) {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 24))
                                .foregroundColor(.gray)
                        }
                    }

                    // Current price
                    VStack(spacing: 8) {
                        Text("Current Price")
                            .font(.system(size: 14))
                            .foregroundColor(.gray)
                        Text("$\(investment.currentPrice, specifier: "%.2f")")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(.cyan)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.white.opacity(0.05))
                    )

                    // Order type
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Order Type")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)

                        HStack(spacing: 12) {
                            ForEach(OrderType.allCases, id: \.self) { type in
                                Button(action: {
                                    withAnimation {
                                        orderType = type
                                    }
                                }) {
                                    VStack(spacing: 8) {
                                        Text(type.rawValue)
                                            .font(.system(size: 16, weight: .semibold))
                                        Text(type.description)
                                            .font(.system(size: 10))
                                            .multilineTextAlignment(.center)
                                    }
                                    .foregroundColor(orderType == type ? .black : .white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(orderType == type ? Color.cyan : Color.white.opacity(0.05))
                                    )
                                }
                            }
                        }
                    }

                    // Shares input
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Number of Shares")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.gray)

                        TextField("0.00", text: $shares)
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                            .keyboardType(.decimalPad)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.05))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                    )
                            )
                    }

                    // Estimated total
                    VStack(spacing: 12) {
                        HStack {
                            Text("Estimated Total")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                            Spacer()
                            Text("$\(estimatedTotal, specifier: "%.2f")")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                        }

                        if action == .buy {
                            HStack {
                                Text("Available Balance")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                                Spacer()
                                Text("$45,678.90")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.green)
                            }
                        } else {
                            HStack {
                                Text("Available Shares")
                                    .font(.system(size: 12))
                                    .foregroundColor(.gray)
                                Spacer()
                                Text("\(investment.shares, specifier: "%.4f")")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.cyan)
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white.opacity(0.05))
                    )

                    // Action button
                    Button(action: processTrade) {
                        HStack {
                            if isProcessing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .black))
                            } else {
                                Image(systemName: action == .buy ? "arrow.up.circle.fill" : "arrow.down.circle.fill")
                                    .font(.system(size: 20))
                                Text("\(action.rawValue) \(investment.symbol)")
                                    .font(.system(size: 18, weight: .bold))
                            }
                        }
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    action == .buy ?
                                    LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing) :
                                    LinearGradient(colors: [.red, .orange], startPoint: .leading, endPoint: .trailing)
                                )
                        )
                        .shadow(color: (action == .buy ? Color.cyan : Color.red).opacity(0.3), radius: 10, x: 0, y: 5)
                    }
                    .disabled(shares.isEmpty || isProcessing)
                    .opacity(shares.isEmpty ? 0.5 : 1)
                }
                .padding()
            }

            if showSuccess {
                SuccessOverlay()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showSuccess = false
                            }
                            dismiss()
                        }
                    }
            }
        }
    }

    private func processTrade() {
        isProcessing = true

        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isProcessing = false
            withAnimation {
                showSuccess = true
            }
        }
    }
}

#Preview {
    InvestmentDetailView(
        investment: WealthInvestment(
            symbol: "AAPL",
            name: "Apple Inc.",
            type: .stock,
            shares: 45,
            currentPrice: 195.89,
            purchasePrice: 172.50,
            historicalPrices: WealthViewModel.generateHistoricalPrices(base: 195.89, days: 90, volatility: 0.02)
        )
    )
}
