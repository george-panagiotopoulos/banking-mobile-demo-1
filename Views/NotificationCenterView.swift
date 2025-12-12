import SwiftUI

struct NotificationCenterView: View {
    @Environment(\.dismiss) var dismiss
    @State private var notifications: [NotificationItem] = []
    @State private var selectedFilter: NotificationFilter = .all

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color.black,
                        Color(hex: "0A0A1F"),
                        Color(hex: "1A0A2E")
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Filter Pills
                    filterSection

                    if filteredNotifications.isEmpty {
                        emptyStateView
                    } else {
                        notificationsList
                    }
                }
            }
            .navigationTitle("Notifications")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: markAllAsRead) {
                        Text("Mark All Read")
                            .font(.subheadline)
                            .foregroundColor(Color(hex: "00F5FF"))
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(Color(hex: "00F5FF"))
                }
            }
        }
        .onAppear {
            loadNotifications()
        }
    }

    // MARK: - Filter Section

    private var filterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(NotificationFilter.allCases, id: \.self) { filter in
                    FilterPill(
                        title: filter.title,
                        icon: filter.icon,
                        isSelected: selectedFilter == filter,
                        count: notificationCount(for: filter)
                    ) {
                        withAnimation(.spring(response: 0.3)) {
                            selectedFilter = filter
                        }
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 12)
        }
        .background(Color.black.opacity(0.3))
    }

    // MARK: - Notifications List

    private var notificationsList: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredNotifications) { notification in
                    NotificationCard(notification: notification) {
                        markAsRead(notification)
                    } onDelete: {
                        deleteNotification(notification)
                    }
                }
            }
            .padding()
        }
    }

    // MARK: - Empty State

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "00F5FF").opacity(0.2),
                                Color(hex: "7B2FF7").opacity(0.1)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: selectedFilter.icon)
                    .font(.system(size: 50))
                    .foregroundColor(Color(hex: "00F5FF").opacity(0.5))
            }

            VStack(spacing: 8) {
                Text("No Notifications")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("You're all caught up! Check back later for updates.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Spacer()
        }
    }

    // MARK: - Computed Properties

    private var filteredNotifications: [NotificationItem] {
        if selectedFilter == .all {
            return notifications
        }
        return notifications.filter { $0.type == selectedFilter.type }
    }

    private func notificationCount(for filter: NotificationFilter) -> Int {
        if filter == .all {
            return notifications.count
        }
        return notifications.filter { $0.type == filter.type }.count
    }

    // MARK: - Actions

    private func loadNotifications() {
        notifications = [
            NotificationItem(
                id: "1",
                type: .transaction,
                title: "Payment Received",
                message: "You received $2,500.00 from Acme Corp",
                timestamp: Date(),
                isRead: false,
                icon: "arrow.down.circle.fill",
                iconColor: Color.green
            ),
            NotificationItem(
                id: "2",
                type: .achievement,
                title: "Achievement Unlocked!",
                message: "Savings Master - You maintained 20% savings rate for 6 months",
                timestamp: Calendar.current.date(byAdding: .hour, value: -2, to: Date()) ?? Date(),
                isRead: false,
                icon: "trophy.fill",
                iconColor: Color(hex: "FFD700")
            ),
            NotificationItem(
                id: "3",
                type: .transaction,
                title: "Card Payment",
                message: "Payment of $45.99 at Premium Coffee Shop",
                timestamp: Calendar.current.date(byAdding: .hour, value: -4, to: Date()) ?? Date(),
                isRead: true,
                icon: "creditcard.fill",
                iconColor: Color(hex: "00F5FF")
            ),
            NotificationItem(
                id: "4",
                type: .challenge,
                title: "Challenge Progress",
                message: "You're 75% complete with 'Save $10K this month'",
                timestamp: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
                isRead: true,
                icon: "target",
                iconColor: Color(hex: "7B2FF7")
            ),
            NotificationItem(
                id: "5",
                type: .security,
                title: "Security Alert",
                message: "New device login detected from iPhone 15 Pro",
                timestamp: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date(),
                isRead: true,
                icon: "shield.checkmark.fill",
                iconColor: Color(hex: "FF6B6B")
            ),
            NotificationItem(
                id: "6",
                type: .offer,
                title: "Exclusive Offer",
                message: "Upgrade to Private Banking and get 2.5% APY on savings",
                timestamp: Calendar.current.date(byAdding: .day, value: -2, to: Date()) ?? Date(),
                isRead: true,
                icon: "gift.fill",
                iconColor: Color(hex: "4ECDC4")
            ),
            NotificationItem(
                id: "7",
                type: .achievement,
                title: "Level Up!",
                message: "Congratulations! You've reached Level 12",
                timestamp: Calendar.current.date(byAdding: .day, value: -3, to: Date()) ?? Date(),
                isRead: true,
                icon: "star.fill",
                iconColor: Color(hex: "FFD700")
            )
        ]
    }

    private func markAsRead(_ notification: NotificationItem) {
        if let index = notifications.firstIndex(where: { $0.id == notification.id }) {
            withAnimation {
                notifications[index].isRead = true
            }
        }
    }

    private func deleteNotification(_ notification: NotificationItem) {
        withAnimation {
            notifications.removeAll { $0.id == notification.id }
        }
    }

    private func markAllAsRead() {
        withAnimation {
            for index in notifications.indices {
                notifications[index].isRead = true
            }
        }
    }
}

// MARK: - Supporting Views

struct FilterPill: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let count: Int
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.subheadline)

                Text(title)
                    .font(.subheadline)
                    .fontWeight(.medium)

                if count > 0 {
                    Text("\(count)")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(isSelected ? .white : Color(hex: "00F5FF"))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(isSelected ? Color(hex: "00F5FF") : Color(hex: "00F5FF").opacity(0.2))
                        .cornerRadius(8)
                }
            }
            .foregroundColor(isSelected ? .white : .gray)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                isSelected ?
                    LinearGradient(
                        colors: [
                            Color(hex: "00F5FF"),
                            Color(hex: "7B2FF7")
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    ) :
                    LinearGradient(colors: [Color.white.opacity(0.1)], startPoint: .leading, endPoint: .trailing)
            )
            .cornerRadius(20)
        }
    }
}

struct NotificationCard: View {
    let notification: NotificationItem
    let onTap: () -> Void
    let onDelete: () -> Void

    var body: some View {
        GlassCard {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(notification.iconColor.opacity(0.2))
                        .frame(width: 50, height: 50)

                    Image(systemName: notification.icon)
                        .font(.title3)
                        .foregroundColor(notification.iconColor)
                }

                // Content
                VStack(alignment: .leading, spacing: 6) {
                    Text(notification.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)

                    Text(notification.message)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .lineLimit(2)

                    Text(notification.timeAgo)
                        .font(.caption2)
                        .foregroundColor(Color(hex: "00F5FF"))
                }

                Spacer()

                // Unread indicator
                if !notification.isRead {
                    Circle()
                        .fill(Color(hex: "00F5FF"))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(16)
        }
        .opacity(notification.isRead ? 0.7 : 1.0)
        .onTapGesture {
            onTap()
        }
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Models

struct NotificationItem: Identifiable {
    let id: String
    let type: NotificationType
    let title: String
    let message: String
    let timestamp: Date
    var isRead: Bool
    let icon: String
    let iconColor: Color

    var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: timestamp, relativeTo: Date())
    }
}

enum NotificationType {
    case transaction
    case achievement
    case challenge
    case offer
    case security
}

enum NotificationFilter: CaseIterable {
    case all
    case transactions
    case achievements
    case challenges
    case offers
    case security

    var title: String {
        switch self {
        case .all: return "All"
        case .transactions: return "Transactions"
        case .achievements: return "Achievements"
        case .challenges: return "Challenges"
        case .offers: return "Offers"
        case .security: return "Security"
        }
    }

    var icon: String {
        switch self {
        case .all: return "tray.fill"
        case .transactions: return "arrow.left.arrow.right"
        case .achievements: return "trophy.fill"
        case .challenges: return "target"
        case .offers: return "gift.fill"
        case .security: return "shield.fill"
        }
    }

    var type: NotificationType? {
        switch self {
        case .all: return nil
        case .transactions: return .transaction
        case .achievements: return .achievement
        case .challenges: return .challenge
        case .offers: return .offer
        case .security: return .security
        }
    }
}

#Preview {
    NotificationCenterView()
}
