//
//  MainTabView.swift
//  NexusBank
//
//  Main tab navigation container
//

import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .dashboard

    enum Tab {
        case dashboard
        case transactions
        case wealth
        case lifestyle
        case profile
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Background
            NexusTheme.Colors.primaryBackground
                .ignoresSafeArea()

            // Content
            Group {
                switch selectedTab {
                case .dashboard:
                    DashboardView()
                case .transactions:
                    TransactionsView()
                case .wealth:
                    WealthView()
                case .lifestyle:
                    LifestyleView()
                case .profile:
                    ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            // Custom Tab Bar
            CustomTabBar(selectedTab: $selectedTab)
        }
        .ignoresSafeArea(.keyboard)
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selectedTab: MainTabView.Tab
    @Namespace private var animation

    var body: some View {
        HStack(spacing: 0) {
            TabBarButton(
                icon: "chart.bar.fill",
                title: "Dashboard",
                tab: .dashboard,
                selectedTab: $selectedTab,
                animation: animation
            )

            TabBarButton(
                icon: "arrow.left.arrow.right",
                title: "Activity",
                tab: .transactions,
                selectedTab: $selectedTab,
                animation: animation
            )

            TabBarButton(
                icon: "chart.line.uptrend.xyaxis",
                title: "Wealth",
                tab: .wealth,
                selectedTab: $selectedTab,
                animation: animation
            )

            TabBarButton(
                icon: "star.fill",
                title: "Lifestyle",
                tab: .lifestyle,
                selectedTab: $selectedTab,
                animation: animation
            )

            TabBarButton(
                icon: "person.fill",
                title: "Profile",
                tab: .profile,
                selectedTab: $selectedTab,
                animation: animation
            )
        }
        .padding(.horizontal, NexusTheme.Spacing.md)
        .padding(.vertical, NexusTheme.Spacing.sm)
        .background(
            RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.large)
                .fill(NexusTheme.Colors.cardBackground.opacity(0.95))
                .overlay(
                    RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.large)
                        .stroke(Color.white.opacity(0.1), lineWidth: 1)
                )
                .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: -5)
        )
        .padding(.horizontal, NexusTheme.Spacing.md)
        .padding(.bottom, NexusTheme.Spacing.sm)
    }
}

// MARK: - Tab Bar Button

struct TabBarButton: View {
    let icon: String
    let title: String
    let tab: MainTabView.Tab
    @Binding var selectedTab: MainTabView.Tab
    let animation: Namespace.ID

    var isSelected: Bool {
        selectedTab == tab
    }

    var body: some View {
        Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                selectedTab = tab
            }
        }) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? NexusTheme.Colors.neonCyan : NexusTheme.Colors.textTertiary)
                    .frame(height: 24)

                Text(title)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(isSelected ? NexusTheme.Colors.neonCyan : NexusTheme.Colors.textTertiary)
                    .lineLimit(1)

                if isSelected {
                    Circle()
                        .fill(NexusTheme.Colors.neonCyan)
                        .frame(width: 4, height: 4)
                        .matchedGeometryEffect(id: "tab", in: animation)
                } else {
                    Circle()
                        .fill(Color.clear)
                        .frame(width: 4, height: 4)
                }
            }
            .frame(maxWidth: .infinity)
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
}
