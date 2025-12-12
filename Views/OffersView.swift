import SwiftUI

struct OffersView: View {
    @StateObject private var viewModel = LifestyleViewModel()
    @Environment(\.dismiss) private var dismiss

    var category: OfferCategory?
    var preselectedOffer: Offer?

    @State private var selectedOffer: Offer?
    @State private var selectedCategory: OfferCategory?
    @State private var searchQuery = ""
    @State private var showRedemptionConfirmation = false
    @State private var sortBy: SortOption = .cashback

    enum SortOption: String, CaseIterable {
        case cashback = "Highest Cashback"
        case discount = "Best Discount"
        case expiring = "Expiring Soon"
        case newest = "Newest First"

        var icon: String {
            switch self {
            case .cashback: return "arrow.clockwise"
            case .discount: return "percent"
            case .expiring: return "clock"
            case .newest: return "sparkles"
            }
        }
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Header with member tier
                    headerSection

                    // Search bar
                    searchSection

                    // Category filters
                    if selectedOffer == nil {
                        categoryFilterSection
                    }

                    // Sort options
                    if selectedOffer == nil {
                        sortSection
                    }

                    // Offer list or selected offer details
                    if let offer = selectedOffer {
                        selectedOfferView(offer)
                    } else {
                        offerListSection
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Exclusive Offers")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showRedemptionConfirmation) {
            if let offer = selectedOffer {
                OfferRedemptionView(offer: offer, viewModel: viewModel)
            }
        }
        .onAppear {
            if let cat = category {
                selectedCategory = cat
            }
            if let preselected = preselectedOffer {
                selectedOffer = preselected
            }
        }
    }

    // MARK: - Header Section

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Member Offers")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Text("Exclusive deals with cashback rewards")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            // Member tier badge
            VStack(spacing: 4) {
                Image(systemName: "crown.fill")
                    .font(.title3)
                    .foregroundStyle(viewModel.userTier.color)

                Text(viewModel.userTier.rawValue)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(viewModel.userTier.color)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(viewModel.userTier.color.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(viewModel.userTier.color.opacity(0.5), lineWidth: 1)
                    )
            )
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(
                            LinearGradient(colors: [.yellow.opacity(0.5), .orange.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                )
        )
    }

    // MARK: - Search Section

    private var searchSection: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)

            TextField("Search offers...", text: $searchQuery)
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
                        .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                )
        )
    }

    // MARK: - Category Filter Section

    private var categoryFilterSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                categoryChip(category: nil, label: "All Offers")

                ForEach(OfferCategory.allCases, id: \.self) { category in
                    categoryChip(category: category, label: category.rawValue)
                }
            }
        }
    }

    private func categoryChip(category: OfferCategory?, label: String) -> some View {
        Button(action: { withAnimation { selectedCategory = category } }) {
            HStack(spacing: 6) {
                if let cat = category {
                    Image(systemName: cat.icon)
                } else {
                    Image(systemName: "tag.fill")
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
                          LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing) :
                          LinearGradient(colors: [Color.gray.opacity(0.3)], startPoint: .leading, endPoint: .trailing)
                    )
            )
        }
    }

    // MARK: - Sort Section

    private var sortSection: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(SortOption.allCases, id: \.self) { option in
                    sortButton(option)
                }
            }
        }
    }

    private func sortButton(_ option: SortOption) -> some View {
        Button(action: { sortBy = option }) {
            HStack(spacing: 6) {
                Image(systemName: option.icon)
                Text(option.rawValue)
            }
            .font(.caption)
            .foregroundColor(sortBy == option ? .white : .gray)
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(sortBy == option ? Color.yellow.opacity(0.3) : Color.clear)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(sortBy == option ? Color.yellow : Color.gray.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Offer List Section

    private var offerListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Available Offers")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                Text("\(filteredOffers.count) offers")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            if filteredOffers.isEmpty {
                emptyStateView
            } else {
                ForEach(filteredOffers) { offer in
                    Button(action: { withAnimation { selectedOffer = offer } }) {
                        OfferListCard(offer: offer)
                    }
                }
            }
        }
    }

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "tag.slash")
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))

            Text("No offers available")
                .font(.headline)
                .foregroundColor(.white)

            Text("Check back later for exclusive deals matching your criteria")
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(40)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.1))
        )
    }

    private var filteredOffers: [Offer] {
        viewModel.searchQuery = searchQuery
        viewModel.selectedOfferCategory = selectedCategory
        var filtered = viewModel.filteredOffers

        // Apply sorting
        switch sortBy {
        case .cashback:
            filtered.sort { $0.cashbackPercent > $1.cashbackPercent }
        case .discount:
            filtered.sort { $0.discount.count > $1.discount.count } // Simple heuristic
        case .expiring:
            filtered.sort { $0.validUntil < $1.validUntil }
        case .newest:
            filtered.sort { $0.id > $1.id } // Assume newer offers have higher IDs
        }

        return filtered
    }

    // MARK: - Selected Offer View

    private func selectedOfferView(_ offer: Offer) -> some View {
        VStack(spacing: 24) {
            // Back button
            HStack {
                Button(action: { withAnimation { selectedOffer = nil } }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back to offers")
                    }
                    .foregroundColor(.yellow)
                }
                Spacer()
            }

            // Merchant logo
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [.yellow.opacity(0.3), .orange.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(height: 200)
                    .cornerRadius(20)

                VStack(spacing: 16) {
                    Image(systemName: offer.category.icon)
                        .font(.system(size: 80))
                        .foregroundColor(.white.opacity(0.5))

                    Text(offer.merchant)
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }

                if let tier = offer.exclusiveTier {
                    VStack {
                        HStack {
                            Spacer()
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                Text(tier.rawValue)
                            }
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(tier.color)
                            )
                        }
                        .padding()

                        Spacer()
                    }
                }
            }

            // Offer details
            VStack(alignment: .leading, spacing: 16) {
                Text(offer.title)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                // Highlight boxes
                HStack(spacing: 12) {
                    highlightCard(
                        icon: "percent",
                        title: "Discount",
                        value: offer.discount,
                        color: .orange
                    )

                    highlightCard(
                        icon: "arrow.clockwise",
                        title: "Cashback",
                        value: "\(Int(offer.cashbackPercent))%",
                        color: .green
                    )
                }

                Divider()
                    .background(Color.gray.opacity(0.3))

                // Category
                HStack {
                    Image(systemName: offer.category.icon)
                        .foregroundColor(.yellow)
                    Text(offer.category.rawValue)
                        .font(.subheadline)
                        .foregroundColor(.white)

                    Spacer()

                    Label("Valid until \(offer.validUntil.formatted(date: .abbreviated, time: .omitted))", systemImage: "clock")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Divider()
                    .background(Color.gray.opacity(0.3))

                // Terms and conditions
                VStack(alignment: .leading, spacing: 8) {
                    Text("Terms & Conditions")
                        .font(.headline)
                        .foregroundColor(.white)

                    Text(offer.terms)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                        .lineSpacing(4)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.black.opacity(0.3))
                        )
                }

                // How it works
                VStack(alignment: .leading, spacing: 12) {
                    Text("How to Redeem")
                        .font(.headline)
                        .foregroundColor(.white)

                    VStack(alignment: .leading, spacing: 8) {
                        redemptionStep(number: 1, text: "Tap 'Redeem Offer' button below")
                        redemptionStep(number: 2, text: "Show QR code or promo code at checkout")
                        redemptionStep(number: 3, text: "Discount applies automatically")
                        redemptionStep(number: 4, text: "Cashback credited within 2-3 business days")
                    }
                }

                // Redemption button
                VStack(spacing: 12) {
                    Button(action: { showRedemptionConfirmation = true }) {
                        HStack {
                            Image(systemName: "qrcode")
                            Text("Redeem Offer")
                        }
                        .font(.headline)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                        )
                        .cornerRadius(12)
                    }

                    Text("Offer can be redeemed once per month")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(.systemGray6).opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    private func highlightCard(icon: String, title: String, value: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            Text(title)
                .font(.caption)
                .foregroundColor(.gray)

            Text(value)
                .font(.headline)
                .fontWeight(.bold)
                .foregroundColor(.white)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(color.opacity(0.3), lineWidth: 1)
                )
        )
    }

    private func redemptionStep(number: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.caption)
                .fontWeight(.bold)
                .foregroundColor(.black)
                .frame(width: 24, height: 24)
                .background(
                    Circle()
                        .fill(
                            LinearGradient(colors: [.yellow, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                )

            Text(text)
                .font(.subheadline)
                .foregroundColor(.white)
        }
    }
}

// MARK: - Supporting Views

struct OfferListCard: View {
    let offer: Offer

    var body: some View {
        HStack(spacing: 16) {
            // Icon
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(colors: [.yellow.opacity(0.3), .orange.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: 80, height: 80)

                Image(systemName: offer.category.icon)
                    .font(.system(size: 35))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(offer.category.rawValue)
                        .font(.caption2)
                        .foregroundColor(.orange)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.orange.opacity(0.2))
                        )

                    if let tier = offer.exclusiveTier {
                        HStack(spacing: 2) {
                            Image(systemName: "crown.fill")
                                .font(.caption2)
                            Text(tier.rawValue)
                                .font(.caption2)
                        }
                        .foregroundColor(tier.color)
                    }

                    Spacer()
                }

                Text(offer.merchant)
                    .font(.caption)
                    .foregroundColor(.gray)

                Text(offer.title)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .lineLimit(2)

                HStack(spacing: 12) {
                    Label(offer.discount, systemImage: "percent")
                        .font(.caption)
                        .foregroundColor(.orange)
                        .lineLimit(1)

                    Label("\(Int(offer.cashbackPercent))% back", systemImage: "arrow.clockwise")
                        .font(.caption)
                        .foregroundColor(.green)
                }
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
                        .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                )
        )
    }
}

struct OfferRedemptionView: View {
    @Environment(\.dismiss) private var dismiss
    let offer: Offer
    let viewModel: LifestyleViewModel

    @State private var promoCode = ""
    @State private var showQRCode = false

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Merchant info
                        VStack(spacing: 12) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(colors: [.yellow.opacity(0.3), .orange.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                                    )
                                    .frame(width: 100, height: 100)

                                Image(systemName: offer.category.icon)
                                    .font(.system(size: 50))
                                    .foregroundColor(.white)
                            }

                            Text(offer.merchant)
                                .font(.title2)
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Text(offer.title)
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top)

                        // QR Code
                        VStack(spacing: 16) {
                            Text("Show this code at checkout")
                                .font(.headline)
                                .foregroundColor(.white)

                            ZStack {
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(Color.white)
                                    .frame(width: 250, height: 250)

                                // QR code placeholder
                                VStack(spacing: 8) {
                                    Image(systemName: "qrcode")
                                        .font(.system(size: 100))
                                        .foregroundColor(.black)

                                    Text("Scan to redeem")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                }
                            }
                            .shadow(color: .yellow.opacity(0.3), radius: 20)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color(.systemGray6).opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 20)
                                        .stroke(Color.yellow.opacity(0.3), lineWidth: 1)
                                )
                        )

                        // Promo code
                        VStack(spacing: 12) {
                            Text("Or use promo code")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            HStack {
                                Text(generatePromoCode())
                                    .font(.system(.title3, design: .monospaced))
                                    .fontWeight(.bold)
                                    .foregroundStyle(
                                        LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                                    )

                                Spacer()

                                Button(action: {
                                    UIPasteboard.general.string = generatePromoCode()
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "doc.on.doc")
                                        Text("Copy")
                                    }
                                    .font(.caption)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        Capsule()
                                            .fill(Color.yellow.opacity(0.3))
                                    )
                                }
                            }
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.black.opacity(0.3))
                            )
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6).opacity(0.1))
                        )

                        // Offer details
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Your Discount")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    Text(offer.discount)
                                        .font(.headline)
                                        .foregroundColor(.orange)
                                }

                                Spacer()

                                VStack(alignment: .trailing, spacing: 4) {
                                    Text("Cashback")
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    Text("\(Int(offer.cashbackPercent))%")
                                        .font(.headline)
                                        .foregroundColor(.green)
                                }
                            }

                            Divider().background(Color.gray.opacity(0.3))

                            HStack {
                                Image(systemName: "clock")
                                    .foregroundColor(.yellow)
                                Text("Valid until \(offer.validUntil.formatted(date: .long, time: .omitted))")
                                    .font(.caption)
                                    .foregroundColor(.white)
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

                        Button(action: { dismiss() }) {
                            Text("Done")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                                )
                                .cornerRadius(12)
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

    private func generatePromoCode() -> String {
        "NXB\(offer.merchant.prefix(3).uppercased())\(Int.random(in: 1000...9999))"
    }
}

#Preview {
    NavigationStack {
        OffersView()
    }
}
