import SwiftUI

struct EventTicketsView: View {
    @StateObject private var viewModel = LifestyleViewModel()
    @Environment(\.dismiss) private var dismiss

    var preselectedEvent: Event?

    @State private var selectedEvent: Event?
    @State private var selectedCategory: EventCategory?
    @State private var searchQuery = ""
    @State private var showFilters = false
    @State private var selectedTicketQuantity = 2
    @State private var selectedSeatCategory: SeatCategory = .standard
    @State private var showPurchaseConfirmation = false

    enum SeatCategory: String, CaseIterable {
        case vip = "VIP"
        case premium = "Premium"
        case standard = "Standard"

        var priceMultiplier: Double {
            switch self {
            case .vip: return 3.0
            case .premium: return 2.0
            case .standard: return 1.0
            }
        }

        var icon: String {
            switch self {
            case .vip: return "crown.fill"
            case .premium: return "star.fill"
            case .standard: return "ticket.fill"
            }
        }

        var color: Color {
            switch self {
            case .vip: return Color(red: 1.0, green: 0.84, blue: 0.0)
            case .premium: return .purple
            case .standard: return .blue
            }
        }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Search bar
                    searchSection

                    // Category filters
                    if selectedEvent == nil {
                        categoryFilterSection
                    }

                    // Event list or selected event details
                    if let event = selectedEvent {
                        selectedEventView(event)
                    } else {
                        eventListSection
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Event Tickets")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showPurchaseConfirmation) {
            if let event = selectedEvent {
                TicketPurchaseConfirmationView(
                    event: event,
                    quantity: selectedTicketQuantity,
                    seatCategory: selectedSeatCategory
                )
            }
        }
        .onAppear {
            if let preselected = preselectedEvent {
                selectedEvent = preselected
            }
        }
    }

    // MARK: - Search Section

    private var searchSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            TextField("Search events...", text: $searchQuery)
                .foregroundColor(.white)

            if !searchQuery.isEmpty {
                Button(action: { searchQuery = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                )
        )
    }

    // MARK: - Category Filter Section

    private var categoryFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                categoryChip(category: nil, label: "All Events")

                ForEach(EventCategory.allCases, id: \.self) { category in
                    categoryChip(category: category, label: category.rawValue)
                }
            }
        }
    }

    private func categoryChip(category: EventCategory?, label: String) -> some View {
        Button(action: { withAnimation { selectedCategory = category } }) {
            HStack(spacing: 6) {
                if let cat = category {
                    Image(systemName: cat.icon)
                } else {
                    Image(systemName: "star.fill")
                }
                Text(label)
            }
            .font(.subheadline)
            .fontWeight(selectedCategory == category ? .semibold : .regular)
            .foregroundColor(selectedCategory == category ? .black : .white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                Capsule()
                    .fill(selectedCategory == category ?
                          LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing) :
                          LinearGradient(colors: [Color.gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                    )
            )
        }
    }

    // MARK: - Event List Section

    private var eventListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Upcoming Events")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                Text("\(filteredEvents.count) events")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            ForEach(filteredEvents) { event in
                Button(action: { withAnimation { selectedEvent = event } }) {
                    EventTicketCard(event: event)
                }
            }
        }
    }

    private var filteredEvents: [Event] {
        var filtered = viewModel.events

        if let category = selectedCategory {
            filtered = filtered.filter { $0.category == category }
        }

        if !searchQuery.isEmpty {
            viewModel.searchQuery = searchQuery
            filtered = viewModel.filteredEvents
        }

        return filtered
    }

    // MARK: - Selected Event View

    private func selectedEventView(_ event: Event) -> some View {
        VStack(spacing: 24) {
            // Back button
            HStack {
                Button(action: { withAnimation { selectedEvent = nil } }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back to events")
                    }
                    .foregroundColor(.orange)
                }
                Spacer()
            }

            // Event image
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [.orange.opacity(0.3), .red.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(height: 300)
                    .cornerRadius(20)

                Image(systemName: event.category.icon)
                    .font(.system(size: 100))
                    .foregroundColor(.white.opacity(0.3))

                if event.exclusiveAccess {
                    VStack {
                        HStack {
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "star.fill")
                                Text("EXCLUSIVE")
                            }
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.yellow)
                            )
                        }
                        .padding()

                        Spacer()
                    }
                }
            }

            // Event details
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(event.category.rawValue)
                            .font(.caption)
                            .foregroundColor(.orange)

                        Text(event.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                    }

                    Spacer()
                }

                VStack(alignment: .leading, spacing: 12) {
                    detailRow(icon: "location.fill", text: event.venue)
                    detailRow(icon: "calendar", text: event.date.formatted(date: .long, time: .omitted))
                    detailRow(icon: "clock", text: "Doors open 7:00 PM")
                }

                Divider()
                    .background(Color.gray.opacity(0.3))

                Text(event.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .lineSpacing(4)

                if event.exclusiveAccess {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Exclusive Member Access", systemImage: "star.circle.fill")
                            .font(.headline)
                            .foregroundColor(.yellow)

                        Text("Priority seating • Meet & greet access • Backstage tour • VIP lounge")
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.yellow.opacity(0.1))
                            )
                    }
                }

                // Seat category selection
                VStack(alignment: .leading, spacing: 12) {
                    Text("Select Seat Category")
                        .font(.headline)
                        .foregroundColor(.white)

                    ForEach(SeatCategory.allCases, id: \.self) { category in
                        seatCategoryButton(category)
                    }
                }

                // Ticket quantity
                VStack(alignment: .leading, spacing: 12) {
                    Text("Number of Tickets")
                        .font(.headline)
                        .foregroundColor(.white)

                    HStack {
                        Button(action: { if selectedTicketQuantity > 1 { selectedTicketQuantity -= 1 } }) {
                            Image(systemName: "minus.circle.fill")
                                .font(.title2)
                                .foregroundColor(selectedTicketQuantity > 1 ? .orange : .gray)
                        }

                        Text("\(selectedTicketQuantity)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)

                        Button(action: { if selectedTicketQuantity < 10 { selectedTicketQuantity += 1 } }) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                                .foregroundColor(selectedTicketQuantity < 10 ? .orange : .gray)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.black.opacity(0.3))
                    )
                }

                // Pricing
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Total Price")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text("$\(Int(estimatedPrice))")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))

                                Text("for \(selectedTicketQuantity) tickets")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }

                        Spacer()
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6).opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                            )
                    )

                    Button(action: { showPurchaseConfirmation = true }) {
                        Text("Purchase Tickets")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing)
                            )
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemGray6).opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    private func seatCategoryButton(_ category: SeatCategory) -> some View {
        Button(action: { selectedSeatCategory = category }) {
            HStack {
                Image(systemName: category.icon)
                    .foregroundColor(category.color)

                VStack(alignment: .leading, spacing: 4) {
                    Text(category.rawValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                    Text("$\(Int(basePrice * category.priceMultiplier)) per ticket")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                if selectedSeatCategory == category {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(category.color)
                }
            }
            .foregroundColor(.white)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(selectedSeatCategory == category ? category.color.opacity(0.2) : Color.black.opacity(0.3))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(selectedSeatCategory == category ? category.color : Color.clear, lineWidth: 2)
                    )
            )
        }
    }

    private var basePrice: Double {
        // Extract base price from price range
        guard let event = selectedEvent else { return 100 }
        let priceString = event.priceRange.components(separatedBy: " - ").first ?? "$100"
        return Double(priceString.replacingOccurrences(of: "$", with: "")) ?? 100
    }

    private var estimatedPrice: Double {
        basePrice * selectedSeatCategory.priceMultiplier * Double(selectedTicketQuantity)
    }

    private func detailRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 24)
            Text(text)
                .font(.subheadline)
                .foregroundColor(.white)
        }
    }
}

// MARK: - Supporting Views

struct EventTicketCard: View {
    let event: Event

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image section
            ZStack(alignment: .topTrailing) {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [.orange.opacity(0.3), .red.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(height: 160)

                Image(systemName: event.category.icon)
                    .font(.system(size: 60))
                    .foregroundColor(.white.opacity(0.3))

                if event.exclusiveAccess {
                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                        Text("EXCLUSIVE")
                    }
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.yellow)
                    )
                    .padding()
                }
            }

            // Details section
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(event.category.rawValue)
                        .font(.caption)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.orange.opacity(0.2))
                        )

                    Spacer()
                }

                Text(event.title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    Label(event.venue, systemImage: "location.fill")
                    Spacer()
                    Label(event.date.formatted(date: .abbreviated, time: .omitted), systemImage: "calendar")
                }
                .font(.caption)
                .foregroundColor(.gray)

                Divider()
                    .background(Color.gray.opacity(0.3))

                HStack {
                    Text(event.priceRange)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))

                    Spacer()

                    Image(systemName: "chevron.right")
                        .foregroundColor(.gray)
                }
            }
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct TicketPurchaseConfirmationView: View {
    @Environment(\.dismiss) private var dismiss
    let event: Event
    let quantity: Int
    let seatCategory: EventTicketsView.SeatCategory

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Success animation
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(colors: [.green.opacity(0.3), .mint.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                )
                                .frame(width: 120, height: 120)

                            Image(systemName: "checkmark.circle.fill")
                                .font(.system(size: 60))
                                .foregroundColor(.green)
                        }
                        .padding(.top)

                        VStack(spacing: 8) {
                            Text("Tickets Purchased!")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Text("Your tickets have been sent to your email")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }

                        // Ticket details
                        VStack(alignment: .leading, spacing: 16) {
                            HStack {
                                Image(systemName: event.category.icon)
                                    .font(.title2)
                                    .foregroundColor(.orange)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(event.title)
                                        .font(.headline)
                                        .foregroundColor(.white)
                                    Text(event.category.rawValue)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }

                                Spacer()
                            }

                            Divider().background(Color.gray.opacity(0.3))

                            VStack(alignment: .leading, spacing: 12) {
                                detailRow(icon: "location.fill", title: "Venue", value: event.venue)
                                detailRow(icon: "calendar", title: "Date", value: event.date.formatted(date: .abbreviated, time: .omitted))
                                detailRow(icon: "ticket.fill", title: "Tickets", value: "\(quantity) × \(seatCategory.rawValue)")
                            }

                            Divider().background(Color.gray.opacity(0.3))

                            VStack(alignment: .leading, spacing: 8) {
                                Text("Confirmation Number")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Text("TIX-\(UUID().uuidString.prefix(10).uppercased())")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6).opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                                )
                        )

                        VStack(spacing: 12) {
                            Button(action: { /* Add to wallet */ }) {
                                HStack {
                                    Image(systemName: "wallet.pass")
                                    Text("Add to Apple Wallet")
                                }
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(Color.white)
                                .cornerRadius(12)
                            }

                            Button(action: { dismiss() }) {
                                Text("Done")
                                    .font(.headline)
                                    .foregroundColor(.black)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(
                                        LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing)
                                    )
                                    .cornerRadius(12)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                }
            }
        }
    }

    private func detailRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.orange)
                .frame(width: 24)
            Text(title)
                .foregroundColor(.gray)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
                .foregroundColor(.white)
        }
        .font(.subheadline)
    }
}

#Preview {
    NavigationStack {
        EventTicketsView()
    }
}
