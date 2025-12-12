//
//  WealthView.swift
//  NexusBank
//
//  Created by NexusBank on 12/12/2025.
//

import SwiftUI
import Charts

struct WealthView: View {
    @StateObject private var viewModel = WealthViewModel()
    @State private var showInvestmentDetail: WealthInvestment?
    @State private var selectedType: InvestmentType?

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
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Portfolio")
                                .font(.system(size: 32, weight: .bold, design: .rounded))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.cyan, .blue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )

                            Text("Wealth Management")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }

                        Spacer()

                        Button(action: { viewModel.refreshData() }) {
                            Image(systemName: "arrow.clockwise")
                                .font(.system(size: 20))
                                .foregroundColor(.cyan)
                                .padding(12)
                                .background(
                                    Circle()
                                        .fill(Color.white.opacity(0.05))
                                        .overlay(
                                            Circle()
                                                .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                        )
                                )
                        }
                    }
                    .padding(.horizontal)

                    // Portfolio value card
                    PortfolioValueCard(stats: viewModel.portfolioStats)
                        .padding(.horizontal)

                    // Time range selector
                    TimeRangeSelector(selectedRange: $viewModel.selectedTimeRange)
                        .padding(.horizontal)

                    // Portfolio chart
                    PortfolioChartView(
                        investments: viewModel.investments,
                        timeRange: viewModel.selectedTimeRange
                    )
                    .frame(height: 250)
                    .padding(.horizontal)

                    // Asset allocation
                    VStack(spacing: 16) {
                        HStack {
                            Text("Asset Allocation")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)

                            Spacer()
                        }

                        AssetAllocationView(allocations: viewModel.getAssetAllocation())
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
                    .padding(.horizontal)

                    // Investment type filter
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            InvestmentTypeChip(
                                type: nil,
                                isSelected: selectedType == nil,
                                title: "All"
                            ) {
                                withAnimation {
                                    selectedType = nil
                                }
                            }

                            ForEach(InvestmentType.allCases, id: \.self) { type in
                                InvestmentTypeChip(
                                    type: type,
                                    isSelected: selectedType == type
                                ) {
                                    withAnimation {
                                        selectedType = type
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Holdings list
                    VStack(spacing: 12) {
                        HStack {
                            Text("Holdings")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)

                            Spacer()

                            Text("\(filteredInvestments.count) Assets")
                                .font(.system(size: 14))
                                .foregroundColor(.gray)
                        }
                        .padding(.horizontal)

                        ForEach(filteredInvestments) { investment in
                            InvestmentRow(investment: investment)
                                .onTapGesture {
                                    showInvestmentDetail = investment
                                }
                        }
                        .padding(.horizontal)
                    }

                    .padding(.bottom, 100)
                }
                .padding(.top)
            }
        }
        .sheet(item: $showInvestmentDetail) { investment in
            InvestmentDetailView(investment: investment)
        }
    }

    var filteredInvestments: [WealthInvestment] {
        if let type = selectedType {
            return viewModel.getInvestmentsByType(type)
        }
        return viewModel.investments
    }
}

struct PortfolioValueCard: View {
    let stats: PortfolioStats

    var body: some View {
        VStack(spacing: 16) {
            VStack(spacing: 8) {
                Text("Total Portfolio Value")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)

                Text("$\(stats.totalValue, specifier: "%.2f")")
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
                        Image(systemName: stats.dayChange >= 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 12))
                        Text("$\(abs(stats.dayChange), specifier: "%.2f")")
                            .font(.system(size: 14, weight: .semibold))
                        Text("(\(stats.dayChangePercent, specifier: "%.2f")%)")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(stats.dayChange >= 0 ? .green : .red)

                    Text("Today")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                }
            }

            Divider()
                .background(Color.white.opacity(0.1))

            HStack(spacing: 40) {
                VStack(spacing: 4) {
                    Text("Total Gain")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    HStack(spacing: 4) {
                        Text("$\(stats.totalGain, specifier: "%.2f")")
                            .font(.system(size: 16, weight: .bold))
                        Image(systemName: stats.totalGain >= 0 ? "arrow.up" : "arrow.down")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(stats.totalGain >= 0 ? .green : .red)
                }

                VStack(spacing: 4) {
                    Text("Return")
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                    Text("\(stats.gainPercent, specifier: "%.2f")%")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(stats.gainPercent >= 0 ? .green : .red)
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                )
        )
        .shadow(color: .cyan.opacity(0.2), radius: 20, x: 0, y: 10)
    }
}

struct TimeRangeSelector: View {
    @Binding var selectedRange: WealthViewModel.TimeRange

    var body: some View {
        HStack(spacing: 8) {
            ForEach(WealthViewModel.TimeRange.allCases, id: \.self) { range in
                Button(action: {
                    withAnimation(.spring(response: 0.3)) {
                        selectedRange = range
                    }
                }) {
                    Text(range.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(selectedRange == range ? .black : .cyan)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(selectedRange == range ? Color.cyan : Color.white.opacity(0.05))
                        )
                }
            }
        }
    }
}

struct PortfolioChartView: View {
    let investments: [WealthInvestment]
    let timeRange: WealthViewModel.TimeRange

    var dataPointsForRange: Int {
        switch timeRange {
        case .oneDay: return 1
        case .oneWeek: return 7
        case .oneMonth: return 30
        case .threeMonths: return 90
        case .oneYear: return 90 // Use all available data
        case .all: return 90
        }
    }

    var chartData: [Double] {
        guard !investments.isEmpty else { return [] }
        let maxLength = investments.map { $0.historicalPrices.count }.max() ?? 0
        let startIndex = max(0, maxLength - dataPointsForRange)

        return (startIndex..<maxLength).map { index in
            investments.reduce(0.0) { sum, investment in
                let prices = investment.historicalPrices
                if index < prices.count {
                    return sum + (prices[index] * investment.shares)
                }
                return sum
            }
        }
    }

    var periodLabel: String {
        switch timeRange {
        case .oneDay: return "Today"
        case .oneWeek: return "Past Week"
        case .oneMonth: return "Past Month"
        case .threeMonths: return "Past 3 Months"
        case .oneYear: return "Past Year"
        case .all: return "All Time"
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Performance")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                Spacer()
                Text(periodLabel)
                    .font(.system(size: 12))
                    .foregroundColor(.cyan)
            }

            GeometryReader { geometry in
                ZStack {
                    // Grid lines
                    Path { path in
                        let step = geometry.size.height / 4
                        for i in 0...4 {
                            let y = CGFloat(i) * step
                            path.move(to: CGPoint(x: 0, y: y))
                            path.addLine(to: CGPoint(x: geometry.size.width, y: y))
                        }
                    }
                    .stroke(Color.white.opacity(0.05), lineWidth: 1)

                    // Chart line
                    if !chartData.isEmpty {
                        ChartPath(data: chartData, geometry: geometry)
                            .stroke(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                ),
                                lineWidth: 2
                            )

                        // Fill gradient
                        ChartPath(data: chartData, geometry: geometry, closed: true)
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color.cyan.opacity(0.3),
                                        Color.blue.opacity(0.1),
                                        Color.clear
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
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
                        .stroke(Color.cyan.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

struct ChartPath: Shape {
    let data: [Double]
    let geometry: GeometryProxy
    var closed: Bool = false

    func path(in rect: CGRect) -> Path {
        guard !data.isEmpty else { return Path() }

        let minValue = data.min() ?? 0
        let maxValue = data.max() ?? 1
        let range = maxValue - minValue

        var path = Path()

        let stepX = geometry.size.width / CGFloat(data.count - 1)

        for (index, value) in data.enumerated() {
            let x = CGFloat(index) * stepX
            let normalizedValue = range > 0 ? (value - minValue) / range : 0.5
            let y = geometry.size.height - (CGFloat(normalizedValue) * geometry.size.height)

            if index == 0 {
                path.move(to: CGPoint(x: x, y: y))
            } else {
                path.addLine(to: CGPoint(x: x, y: y))
            }
        }

        if closed {
            path.addLine(to: CGPoint(x: geometry.size.width, y: geometry.size.height))
            path.addLine(to: CGPoint(x: 0, y: geometry.size.height))
            path.closeSubpath()
        }

        return path
    }
}

struct AssetAllocationView: View {
    let allocations: [(type: InvestmentType, percentage: Double)]

    var body: some View {
        VStack(spacing: 16) {
            // Donut chart
            ZStack {
                ForEach(Array(allocations.enumerated()), id: \.offset) { index, allocation in
                    DonutSlice(
                        startAngle: startAngle(for: index),
                        endAngle: endAngle(for: index),
                        color: allocation.type.color
                    )
                }

                Circle()
                    .fill(Color(red: 0.05, green: 0.05, blue: 0.15))
                    .frame(width: 100, height: 100)
            }
            .frame(width: 160, height: 160)

            // Legend
            VStack(spacing: 12) {
                ForEach(allocations, id: \.type) { allocation in
                    HStack {
                        Circle()
                            .fill(allocation.type.color)
                            .frame(width: 12, height: 12)

                        Text(allocation.type.rawValue)
                            .font(.system(size: 14))
                            .foregroundColor(.white)

                        Spacer()

                        Text("\(allocation.percentage, specifier: "%.1f")%")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.cyan)
                    }
                }
            }
        }
    }

    private func startAngle(for index: Int) -> Angle {
        let previousPercentages = allocations.prefix(index).reduce(0.0) { $0 + $1.percentage }
        return Angle(degrees: (previousPercentages / 100.0) * 360.0 - 90.0)
    }

    private func endAngle(for index: Int) -> Angle {
        let previousPercentages = allocations.prefix(index + 1).reduce(0.0) { $0 + $1.percentage }
        return Angle(degrees: (previousPercentages / 100.0) * 360.0 - 90.0)
    }
}

struct DonutSlice: Shape {
    let startAngle: Angle
    let endAngle: Angle
    let color: Color

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        let innerRadius = radius * 0.6

        path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
        path.addArc(center: center, radius: innerRadius, startAngle: endAngle, endAngle: startAngle, clockwise: true)
        path.closeSubpath()

        return path
    }
}

struct InvestmentTypeChip: View {
    let type: InvestmentType?
    let isSelected: Bool
    var title: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let type = type {
                    Image(systemName: type.icon)
                        .font(.system(size: 12))
                    Text(type.rawValue)
                        .font(.system(size: 14, weight: .semibold))
                } else if let title = title {
                    Text(title)
                        .font(.system(size: 14, weight: .semibold))
                }
            }
            .foregroundColor(isSelected ? .black : (type?.color ?? .cyan))
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(isSelected ? (type?.color ?? .cyan) : Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke((type?.color ?? .cyan).opacity(0.5), lineWidth: 1)
                    )
            )
        }
    }
}

struct InvestmentRow: View {
    let investment: WealthInvestment

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                Circle()
                    .fill(investment.type.color.opacity(0.2))
                    .frame(width: 48, height: 48)

                Image(systemName: investment.type.icon)
                    .font(.system(size: 20))
                    .foregroundColor(investment.type.color)
            }

            // Investment info
            VStack(alignment: .leading, spacing: 4) {
                Text(investment.symbol)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)

                HStack(spacing: 8) {
                    Text(investment.name)
                        .font(.system(size: 12))
                        .foregroundColor(.gray)
                        .lineLimit(1)

                    Text(investment.type.rawValue)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundColor(investment.type.color)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(
                            Capsule()
                                .fill(investment.type.color.opacity(0.2))
                        )
                }
            }

            Spacer()

            // Value and gain
            VStack(alignment: .trailing, spacing: 4) {
                Text("$\(investment.value, specifier: "%.2f")")
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(.white)

                HStack(spacing: 4) {
                    Image(systemName: investment.isGaining ? "arrow.up.right" : "arrow.down.right")
                        .font(.system(size: 10))
                    Text("\(investment.gainPercent, specifier: "%.2f")%")
                        .font(.system(size: 12, weight: .semibold))
                }
                .foregroundColor(investment.isGaining ? .green : .red)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white.opacity(0.05))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(investment.type.color.opacity(0.2), lineWidth: 1)
                )
        )
        .shadow(color: investment.type.color.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}

#Preview {
    WealthView()
}
