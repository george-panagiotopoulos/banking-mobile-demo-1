import SwiftUI

struct LifestyleView: View {
    @StateObject private var viewModel = LifestyleViewModel()
    @State private var selectedCategory: LifestyleCategory = .hotels

    enum LifestyleCategory: String, CaseIterable {
        case hotels = "Hotels"
        case travel = "Travel"
        case events = "Events"
        case dining = "Dining"
        case offers = "Shopping Offers"

        var icon: String {
            switch self {
            case .hotels: return "building.2"
            case .travel: return "airplane.departure"
            case .events: return "ticket"
            case .dining: return "fork.knife"
            case .offers: return "tag"
            }
        }

        var gradient: LinearGradient {
            switch self {
            case .hotels:
                return LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .travel:
                return LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .events:
                return LinearGradient(colors: [.orange, .red], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .dining:
                return LinearGradient(colors: [.green, .mint], startPoint: .topLeading, endPoint: .bottomTrailing)
            case .offers:
                return LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                // Sci-fi background
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Header with member tier
                        headerSection

                        // Category selector
                        categorySelector

                        // Content based on selected category
                        switch selectedCategory {
                        case .hotels:
                            hotelSection
                        case .travel:
                            travelSection
                        case .events:
                            eventsSection
                        case .dining:
                            diningSection
                        case .offers:
                            offersSection
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Lifestyle")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: ConciergeView()) {
                        HStack(spacing: 4) {
                            Image(systemName: "person.badge.shield.checkmark")
                            Text("Concierge")
                                .font(.caption)
                        }
                        .foregroundStyle(
                            LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
                        )
                    }
                }
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Welcome to Lifestyle")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Exclusive experiences for premium members")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }

                Spacer()

                // Member tier badge
                memberTierBadge
            }

            // Quick stats
            HStack(spacing: 16) {
                statCard(title: "Available Offers", value: "\(viewModel.offers.count)", icon: "tag.fill", color: .orange)
                statCard(title: "Upcoming Events", value: "\(viewModel.events.count)", icon: "ticket.fill", color: .purple)
                statCard(title: "Partner Hotels", value: "\(viewModel.hotels.count)", icon: "building.2.fill", color: .cyan)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(colors: [.cyan.opacity(0.5), .blue.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                )
        )
    }

    private var memberTierBadge: some View {
        VStack(spacing: 4) {
            Image(systemName: "crown.fill")
                .font(.title2)
                .foregroundStyle(viewModel.userTier.color)

            Text(viewModel.userTier.rawValue)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundColor(viewModel.userTier.color)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(viewModel.userTier.color.opacity(0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(viewModel.userTier.color.opacity(0.5), lineWidth: 1)
                )
        )
    }

    private func statCard(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)
            Text(title)
                .font(.caption2)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }

    // MARK: - Category Selector

    private var categorySelector: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(LifestyleCategory.allCases, id: \.self) { category in
                    categoryButton(category)
                }
            }
            .padding(.horizontal)
        }
    }

    private func categoryButton(_ category: LifestyleCategory) -> some View {
        Button(action: { withAnimation { selectedCategory = category } }) {
            VStack(spacing: 8) {
                Image(systemName: category.icon)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(
                        Circle()
                            .fill(selectedCategory == category ? category.gradient : LinearGradient(colors: [.gray.opacity(0.3)], startPoint: .top, endPoint: .bottom))
                    )

                Text(category.rawValue)
                    .font(.caption)
                    .fontWeight(selectedCategory == category ? .semibold : .regular)
            }
            .foregroundColor(selectedCategory == category ? .white : .gray)
            .frame(width: 80)
        }
    }

    // MARK: - Hotels Section

    private var hotelSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Partner Hotels")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                NavigationLink(destination: HotelBookingView()) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                }
            }

            ForEach(viewModel.hotels.prefix(3)) { hotel in
                NavigationLink(destination: HotelBookingView(preselectedHotel: hotel)) {
                    HotelCardView(hotel: hotel, viewModel: viewModel)
                }
            }
        }
    }

    // MARK: - Travel Section

    private var travelSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Featured Travel Packages")
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.white)

            ForEach(viewModel.travelPackages.filter { $0.featured }) { package in
                TravelPackageCardView(package: package)
            }
        }
    }

    // MARK: - Events Section

    private var eventsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Exclusive Events")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                NavigationLink(destination: EventTicketsView()) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
                }
            }

            ForEach(viewModel.events.prefix(3)) { event in
                NavigationLink(destination: EventTicketsView(preselectedEvent: event)) {
                    EventCardView(event: event)
                }
            }
        }
    }

    // MARK: - Dining Section

    private var diningSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Fine Dining Offers")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                NavigationLink(destination: OffersView(category: .dining)) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundStyle(LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing))
                }
            }

            ForEach(viewModel.offers.filter { $0.category == .dining }.prefix(3)) { offer in
                NavigationLink(destination: OffersView(preselectedOffer: offer)) {
                    OfferCardView(offer: offer)
                }
            }
        }
    }

    // MARK: - Offers Section

    private var offersSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Exclusive Offers")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                NavigationLink(destination: OffersView()) {
                    Text("View All")
                        .font(.subheadline)
                        .foregroundStyle(LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing))
                }
            }

            ForEach(viewModel.offers.prefix(4)) { offer in
                NavigationLink(destination: OffersView(preselectedOffer: offer)) {
                    OfferCardView(offer: offer)
                }
            }
        }
    }
}

// MARK: - Supporting Card Views

struct HotelCardView: View {
    let hotel: Hotel
    let viewModel: LifestyleViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image placeholder
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [.cyan.opacity(0.3), .blue.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(height: 180)

                Image(systemName: "building.2.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.white.opacity(0.3))

                // Discount badge
                VStack {
                    HStack {
                        Text("\(Int(hotel.memberDiscount))% OFF")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.orange)
                            )

                        Spacer()
                    }
                    .padding()

                    Spacer()
                }
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(hotel.name)
                    .font(.headline)
                    .foregroundColor(.white)

                HStack {
                    Image(systemName: "location.fill")
                        .font(.caption)
                    Text(hotel.location)
                        .font(.subheadline)
                }
                .foregroundColor(.gray)

                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.yellow)
                    Text(String(format: "%.1f", hotel.rating))
                        .fontWeight(.semibold)

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text("$\(Int(viewModel.calculateDiscountedPrice(hotel: hotel)))")
                            .font(.title3)
                            .fontWeight(.bold)
                            .foregroundStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                        Text("per night")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
                .font(.subheadline)
                .foregroundColor(.white)

                Text(hotel.partnerBenefit)
                    .font(.caption)
                    .foregroundColor(.cyan)
                    .padding(.top, 4)
            }
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct TravelPackageCardView: View {
    let package: TravelPackage

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image placeholder
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [.purple.opacity(0.3), .pink.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(height: 200)

                Image(systemName: "airplane.departure")
                    .font(.system(size: 70))
                    .foregroundColor(.white.opacity(0.3))

                if package.featured {
                    VStack {
                        HStack {
                            Spacer()
                            Text("FEATURED")
                                .font(.caption2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    Capsule()
                                        .fill(Color.pink)
                                )
                        }
                        .padding()

                        Spacer()
                    }
                }
            }

            VStack(alignment: .leading, spacing: 12) {
                Text(package.destination)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text(package.duration)
                    .font(.subheadline)
                    .foregroundColor(.gray)

                Text(package.description)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.8))
                    .lineLimit(2)

                Divider()
                    .background(Color.gray.opacity(0.3))

                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Includes:")
                            .font(.caption2)
                            .foregroundColor(.gray)

                        ForEach(package.includes.prefix(3), id: \.self) { item in
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.caption2)
                                    .foregroundColor(.green)
                                Text(item)
                                    .font(.caption2)
                                    .foregroundColor(.white)
                            }
                        }
                    }

                    Spacer()

                    VStack(alignment: .trailing) {
                        Text("$\(Int(package.price))")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundStyle(LinearGradient(colors: [.purple, .pink], startPoint: .leading, endPoint: .trailing))
                        Text("per person")
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding()
        }
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.purple.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct EventCardView: View {
    let event: Event

    var body: some View {
        HStack(spacing: 16) {
            // Image placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(colors: [.orange.opacity(0.3), .red.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 100, height: 100)

                Image(systemName: event.category.icon)
                    .font(.system(size: 40))
                    .foregroundColor(.white.opacity(0.5))

                if event.exclusiveAccess {
                    VStack {
                        HStack {
                            Spacer()
                            Image(systemName: "star.fill")
                                .font(.caption2)
                                .foregroundColor(.yellow)
                                .padding(6)
                                .background(Circle().fill(Color.black.opacity(0.5)))
                        }
                        Spacer()
                    }
                }
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(event.title)
                    .font(.headline)
                    .foregroundColor(.white)
                    .lineLimit(2)

                HStack {
                    Image(systemName: "location.fill")
                        .font(.caption)
                    Text(event.venue)
                        .font(.caption)
                        .lineLimit(1)
                }
                .foregroundColor(.gray)

                HStack {
                    Image(systemName: "calendar")
                        .font(.caption)
                    Text(event.date, style: .date)
                        .font(.caption)
                }
                .foregroundColor(.gray)

                Text(event.priceRange)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundStyle(LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing))
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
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
    }
}

struct OfferCardView: View {
    let offer: Offer

    var body: some View {
        HStack(spacing: 16) {
            // Merchant logo placeholder
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(colors: [.yellow.opacity(0.3), .orange.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 80, height: 80)

                Image(systemName: offer.category.icon)
                    .font(.system(size: 35))
                    .foregroundColor(.white.opacity(0.5))
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(offer.merchant)
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(offer.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(2)

                Text(offer.discount)
                    .font(.caption)
                    .foregroundColor(.orange)

                HStack {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption2)
                    Text("\(Int(offer.cashbackPercent))% Cashback")
                        .font(.caption2)
                        .fontWeight(.semibold)
                }
                .foregroundColor(.green)
            }

            Spacer()

            if let tier = offer.exclusiveTier {
                VStack {
                    Image(systemName: "crown.fill")
                        .font(.caption)
                        .foregroundColor(tier.color)
                    Text(tier.rawValue)
                        .font(.caption2)
                        .foregroundColor(tier.color)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

#Preview {
    LifestyleView()
}
