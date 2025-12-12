import SwiftUI

struct HotelBookingView: View {
    @StateObject private var viewModel = LifestyleViewModel()
    @Environment(\.dismiss) private var dismiss

    var preselectedHotel: Hotel?

    @State private var selectedHotel: Hotel?
    @State private var checkInDate = Date()
    @State private var checkOutDate = Date().addingTimeInterval(86400 * 3) // 3 days later
    @State private var numberOfGuests = 2
    @State private var numberOfRooms = 1
    @State private var searchLocation = ""
    @State private var showFilters = false
    @State private var priceRange: ClosedRange<Double> = 0...2000
    @State private var minimumRating: Double = 4.0
    @State private var selectedAmenities: Set<String> = []
    @State private var showBookingConfirmation = false

    let availableAmenities = ["Rooftop Pool", "Quantum Spa", "Michelin Restaurant", "Smart Rooms", "Butler Service", "Private Beach", "Sky Bar", "Infinity Pool"]

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    // Search and filters
                    searchSection

                    // Booking details
                    if selectedHotel == nil {
                        bookingDetailsSection
                    }

                    // Hotel list or selected hotel details
                    if let hotel = selectedHotel {
                        selectedHotelView(hotel)
                    } else {
                        hotelListSection
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Hotel Booking")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: { showFilters.toggle() }) {
                    Image(systemName: "slider.horizontal.3")
                        .foregroundColor(.cyan)
                }
            }
        }
        .sheet(isPresented: $showFilters) {
            filtersView
        }
        .sheet(isPresented: $showBookingConfirmation) {
            if let hotel = selectedHotel {
                BookingConfirmationView(hotel: hotel, checkIn: checkInDate, checkOut: checkOutDate, guests: numberOfGuests, rooms: numberOfRooms)
            }
        }
        .onAppear {
            if let preselected = preselectedHotel {
                selectedHotel = preselected
            }
        }
    }

    // MARK: - Search Section

    private var searchSection: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)

                TextField("Search destination or hotel", text: $searchLocation)
                    .foregroundColor(.white)

                if !searchLocation.isEmpty {
                    Button(action: { searchLocation = "" }) {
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
                            .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Booking Details Section

    private var bookingDetailsSection: some View {
        VStack(spacing: 16) {
            Text("Booking Details")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Dates
            HStack(spacing: 12) {
                datePickerCard(title: "Check-in", date: $checkInDate, icon: "calendar.badge.plus")
                datePickerCard(title: "Check-out", date: $checkOutDate, icon: "calendar.badge.minus")
            }

            // Guests and rooms
            HStack(spacing: 12) {
                counterCard(title: "Guests", value: $numberOfGuests, icon: "person.2", range: 1...10)
                counterCard(title: "Rooms", value: $numberOfRooms, icon: "bed.double", range: 1...5)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                )
        )
    }

    private func datePickerCard(title: String, date: Binding<Date>, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundColor(.gray)

            DatePicker("", selection: date, displayedComponents: .date)
                .datePickerStyle(.compact)
                .labelsHidden()
                .accentColor(.cyan)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.3))
        )
    }

    private func counterCard(title: String, value: Binding<Int>, icon: String, range: ClosedRange<Int>) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(title, systemImage: icon)
                .font(.caption)
                .foregroundColor(.gray)

            HStack {
                Button(action: { if value.wrappedValue > range.lowerBound { value.wrappedValue -= 1 } }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title3)
                        .foregroundColor(value.wrappedValue > range.lowerBound ? .cyan : .gray)
                }

                Text("\(value.wrappedValue)")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)

                Button(action: { if value.wrappedValue < range.upperBound { value.wrappedValue += 1 } }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(value.wrappedValue < range.upperBound ? .cyan : .gray)
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.3))
        )
    }

    // MARK: - Hotel List Section

    private var hotelListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Available Hotels")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                Spacer()

                Text("\(filteredHotels.count) results")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            ForEach(filteredHotels) { hotel in
                Button(action: { withAnimation { selectedHotel = hotel } }) {
                    HotelSearchResultCard(hotel: hotel, viewModel: viewModel, nights: numberOfNights)
                }
            }
        }
    }

    private var filteredHotels: [Hotel] {
        var filtered = viewModel.hotels

        if !searchLocation.isEmpty {
            filtered = filtered.filter {
                $0.name.localizedCaseInsensitiveContains(searchLocation) ||
                $0.location.localizedCaseInsensitiveContains(searchLocation)
            }
        }

        filtered = filtered.filter { hotel in
            let price = viewModel.calculateDiscountedPrice(hotel: hotel)
            return price >= priceRange.lowerBound && price <= priceRange.upperBound &&
                   hotel.rating >= minimumRating
        }

        if !selectedAmenities.isEmpty {
            filtered = filtered.filter { hotel in
                selectedAmenities.allSatisfy { hotel.amenities.contains($0) }
            }
        }

        return filtered.sorted { $0.rating > $1.rating }
    }

    private var numberOfNights: Int {
        Calendar.current.dateComponents([.day], from: checkInDate, to: checkOutDate).day ?? 1
    }

    // MARK: - Selected Hotel View

    private func selectedHotelView(_ hotel: Hotel) -> some View {
        VStack(spacing: 24) {
            // Back button
            HStack {
                Button(action: { withAnimation { selectedHotel = nil } }) {
                    HStack {
                        Image(systemName: "chevron.left")
                        Text("Back to results")
                    }
                    .foregroundColor(.cyan)
                }
                Spacer()
            }

            // Hotel image
            ZStack {
                Rectangle()
                    .fill(
                        LinearGradient(colors: [.cyan.opacity(0.3), .blue.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(height: 300)
                    .cornerRadius(20)

                Image(systemName: "building.2.fill")
                    .font(.system(size: 100))
                    .foregroundColor(.white.opacity(0.3))

                VStack {
                    HStack {
                        Text("\(Int(hotel.memberDiscount))% OFF")
                            .font(.subheadline)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Capsule().fill(Color.orange))

                        Spacer()
                    }
                    .padding()

                    Spacer()
                }
            }

            // Hotel details
            VStack(alignment: .leading, spacing: 16) {
                Text(hotel.name)
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.white)

                HStack {
                    Image(systemName: "location.fill")
                    Text(hotel.location)

                    Spacer()

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", hotel.rating))
                            .fontWeight(.semibold)
                    }
                }
                .font(.subheadline)
                .foregroundColor(.gray)

                Divider()
                    .background(Color.gray.opacity(0.3))

                Text(hotel.description)
                    .font(.body)
                    .foregroundColor(.white.opacity(0.8))
                    .lineSpacing(4)

                // Partner benefits
                VStack(alignment: .leading, spacing: 8) {
                    Label("Member Benefits", systemImage: "star.circle.fill")
                        .font(.headline)
                        .foregroundColor(.cyan)

                    Text(hotel.partnerBenefit)
                        .font(.subheadline)
                        .foregroundColor(.white)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.cyan.opacity(0.1))
                        )
                }

                // Amenities
                VStack(alignment: .leading, spacing: 8) {
                    Text("Amenities")
                        .font(.headline)
                        .foregroundColor(.white)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(hotel.amenities, id: \.self) { amenity in
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text(amenity)
                                    .font(.caption)
                                    .foregroundColor(.white)
                                Spacer()
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 12)
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.black.opacity(0.3))
                            )
                        }
                    }
                }

                // Pricing
                VStack(spacing: 12) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Total Price")
                                .font(.subheadline)
                                .foregroundColor(.gray)

                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text("$\(Int(viewModel.calculateDiscountedPrice(hotel: hotel) * Double(numberOfNights * numberOfRooms)))")
                                    .font(.title)
                                    .fontWeight(.bold)
                                    .foregroundStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))

                                Text("for \(numberOfNights) nights")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }

                            Text("Original: $\(Int(hotel.pricePerNight * Double(numberOfNights * numberOfRooms)))")
                                .font(.caption)
                                .foregroundColor(.gray)
                                .strikethrough()
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text("You save")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("$\(Int((hotel.pricePerNight - viewModel.calculateDiscountedPrice(hotel: hotel)) * Double(numberOfNights * numberOfRooms)))")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.green)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray6).opacity(0.1))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                            )
                    )

                    Button(action: { showBookingConfirmation = true }) {
                        Text("Book Now")
                            .font(.headline)
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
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
                            .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                    )
            )
        }
    }

    // MARK: - Filters View

    private var filtersView: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                Form {
                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Price Range: $\(Int(priceRange.lowerBound)) - $\(Int(priceRange.upperBound))")
                                .font(.subheadline)
                                .foregroundColor(.white)

                            // Custom range slider would go here
                            // For now, using simple sliders
                            HStack {
                                Text("$0")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                Slider(value: Binding(
                                    get: { priceRange.upperBound },
                                    set: { priceRange = priceRange.lowerBound...$0 }
                                ), in: 0...2000, step: 50)
                                .accentColor(.cyan)
                                Text("$2000")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                    } header: {
                        Text("Price per Night")
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.1))

                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Minimum Rating: \(String(format: "%.1f", minimumRating))")
                                .font(.subheadline)
                                .foregroundColor(.white)

                            Slider(value: $minimumRating, in: 0...5, step: 0.5)
                                .accentColor(.cyan)
                        }
                    } header: {
                        Text("Rating")
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.1))

                    Section {
                        ForEach(availableAmenities, id: \.self) { amenity in
                            Button(action: {
                                if selectedAmenities.contains(amenity) {
                                    selectedAmenities.remove(amenity)
                                } else {
                                    selectedAmenities.insert(amenity)
                                }
                            }) {
                                HStack {
                                    Image(systemName: selectedAmenities.contains(amenity) ? "checkmark.square.fill" : "square")
                                        .foregroundColor(.cyan)
                                    Text(amenity)
                                        .foregroundColor(.white)
                                }
                            }
                        }
                    } header: {
                        Text("Amenities")
                    }
                    .listRowBackground(Color(.systemGray6).opacity(0.1))
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Filters")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Reset") {
                        priceRange = 0...2000
                        minimumRating = 4.0
                        selectedAmenities.removeAll()
                    }
                    .foregroundColor(.cyan)
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        showFilters = false
                    }
                    .foregroundColor(.cyan)
                }
            }
        }
    }
}

// MARK: - Supporting Views

struct HotelSearchResultCard: View {
    let hotel: Hotel
    let viewModel: LifestyleViewModel
    let nights: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 16) {
                // Image placeholder
                ZStack {
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(colors: [.cyan.opacity(0.3), .blue.opacity(0.5)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        )
                        .frame(width: 120, height: 120)

                    Image(systemName: "building.2.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.white.opacity(0.3))
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(hotel.name)
                        .font(.headline)
                        .foregroundColor(.white)
                        .lineLimit(2)

                    HStack {
                        Image(systemName: "location.fill")
                            .font(.caption)
                        Text(hotel.location)
                            .font(.caption)
                            .lineLimit(1)
                    }
                    .foregroundColor(.gray)

                    HStack(spacing: 4) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(String(format: "%.1f", hotel.rating))
                            .fontWeight(.semibold)

                        Text("•")
                            .foregroundColor(.gray)

                        Text("\(hotel.amenities.count) amenities")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .font(.caption)
                    .foregroundColor(.white)

                    Spacer()

                    HStack {
                        Text("\(Int(hotel.memberDiscount))% OFF")
                            .font(.caption2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Capsule().fill(Color.orange))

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
                }
            }

            Text(hotel.partnerBenefit)
                .font(.caption)
                .foregroundColor(.cyan)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.cyan.opacity(0.1))
                )
        }
        .padding()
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

struct BookingConfirmationView: View {
    @Environment(\.dismiss) private var dismiss
    let hotel: Hotel
    let checkIn: Date
    let checkOut: Date
    let guests: Int
    let rooms: Int

    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Success icon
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
                            Text("Booking Confirmed!")
                                .font(.title)
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Text("Your reservation has been successfully processed")
                                .font(.subheadline)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                        }

                        // Booking details card
                        VStack(alignment: .leading, spacing: 16) {
                            Text(hotel.name)
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.white)

                            Divider().background(Color.gray.opacity(0.3))

                            detailRow(icon: "calendar", title: "Check-in", value: checkIn.formatted(date: .abbreviated, time: .omitted))
                            detailRow(icon: "calendar", title: "Check-out", value: checkOut.formatted(date: .abbreviated, time: .omitted))
                            detailRow(icon: "person.2", title: "Guests", value: "\(guests)")
                            detailRow(icon: "bed.double", title: "Rooms", value: "\(rooms)")

                            Divider().background(Color.gray.opacity(0.3))

                            Text("Confirmation Number")
                                .font(.caption)
                                .foregroundColor(.gray)
                            Text("NXB-\(UUID().uuidString.prefix(8).uppercased())")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundStyle(LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing))
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color(.systemGray6).opacity(0.1))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(Color.cyan.opacity(0.3), lineWidth: 1)
                                )
                        )

                        Button(action: { dismiss() }) {
                            Text("Done")
                                .font(.headline)
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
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

    private func detailRow(icon: String, title: String, value: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.cyan)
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
        HotelBookingView()
    }
}
