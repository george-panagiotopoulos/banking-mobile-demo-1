import SwiftUI
import Combine

// MARK: - Models

struct Hotel: Identifiable, Codable {
    let id: String
    let name: String
    let location: String
    let rating: Double
    let pricePerNight: Double
    let memberDiscount: Double
    let amenities: [String]
    let imageUrl: String
    let description: String
    let partnerBenefit: String
}

struct Event: Identifiable, Codable {
    let id: String
    let title: String
    let category: EventCategory
    let venue: String
    let date: Date
    let priceRange: String
    let imageUrl: String
    let description: String
    let exclusiveAccess: Bool
}

enum EventCategory: String, Codable, CaseIterable {
    case concert = "Concert"
    case sports = "Sports"
    case theater = "Theater"
    case festival = "Festival"

    var icon: String {
        switch self {
        case .concert: return "music.note"
        case .sports: return "sportscourt"
        case .theater: return "theatermasks"
        case .festival: return "party.popper"
        }
    }
}

struct Offer: Identifiable, Codable {
    let id: String
    let merchant: String
    let title: String
    let category: OfferCategory
    let discount: String
    let cashbackPercent: Double
    let validUntil: Date
    let imageUrl: String
    let terms: String
    let exclusiveTier: MemberTier?
}

enum OfferCategory: String, Codable, CaseIterable {
    case dining = "Dining"
    case shopping = "Shopping"
    case travel = "Travel"
    case wellness = "Wellness"
    case entertainment = "Entertainment"

    var icon: String {
        switch self {
        case .dining: return "fork.knife"
        case .shopping: return "bag"
        case .travel: return "airplane"
        case .wellness: return "heart"
        case .entertainment: return "sparkles"
        }
    }
}

enum MemberTier: String, Codable {
    case standard = "Standard"
    case premium = "Premium"
    case elite = "Elite"

    var color: Color {
        switch self {
        case .standard: return .blue
        case .premium: return .purple
        case .elite: return Color(red: 1.0, green: 0.84, blue: 0.0)
        }
    }
}

struct TravelPackage: Identifiable, Codable {
    let id: String
    let destination: String
    let duration: String
    let price: Double
    let includes: [String]
    let imageUrl: String
    let description: String
    let featured: Bool
}

struct ConciergeMessage: Identifiable, Codable {
    let id: String
    let content: String
    let isFromUser: Bool
    let timestamp: Date
}

struct SimpleConciergeRequest: Codable {
    let type: RequestType
    let details: String
    let priority: Priority

    enum RequestType: String, Codable {
        case dining = "Dining Reservation"
        case travel = "Travel Arrangement"
        case event = "Event Tickets"
        case general = "General Inquiry"
    }

    enum Priority: String, Codable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        case urgent = "Urgent"
    }
}

// MARK: - ViewModel

@MainActor
class LifestyleViewModel: ObservableObject {
    @Published var hotels: [Hotel] = []
    @Published var events: [Event] = []
    @Published var offers: [Offer] = []
    @Published var travelPackages: [TravelPackage] = []
    @Published var conciergeMessages: [ConciergeMessage] = []
    @Published var userTier: MemberTier = .premium
    @Published var isLoading = false
    @Published var searchQuery = ""
    @Published var selectedEventCategory: EventCategory?
    @Published var selectedOfferCategory: OfferCategory?

    init() {
        loadMockData()
    }

    // MARK: - Data Loading

    func loadMockData() {
        loadHotels()
        loadEvents()
        loadOffers()
        loadTravelPackages()
        loadConciergeHistory()
    }

    private func loadHotels() {
        hotels = [
            Hotel(
                id: "h1",
                name: "Quantum Suites by Marriott",
                location: "New York, Manhattan",
                rating: 4.8,
                pricePerNight: 599.00,
                memberDiscount: 15.0,
                amenities: ["Rooftop Pool", "Quantum Spa", "Michelin Restaurant", "Smart Rooms"],
                imageUrl: "hotel_quantum",
                description: "Experience luxury redefined in the heart of Manhattan. Our quantum-enhanced suites offer unparalleled comfort with holographic entertainment systems and AI concierge.",
                partnerBenefit: "Complimentary breakfast + spa credit"
            ),
            Hotel(
                id: "h2",
                name: "Nexus Grand Hotel",
                location: "Dubai, Downtown",
                rating: 4.9,
                pricePerNight: 899.00,
                memberDiscount: 20.0,
                amenities: ["Infinity Pool", "Private Beach", "Sky Bar", "Butler Service"],
                imageUrl: "hotel_nexus",
                description: "Soaring above the clouds, Nexus Grand redefines opulence with anti-gravity pools and panoramic views of the digital skyline.",
                partnerBenefit: "Room upgrade + airport transfer"
            ),
            Hotel(
                id: "h3",
                name: "Aurora Resort & Spa",
                location: "Maldives, North Malé Atoll",
                rating: 4.9,
                pricePerNight: 1299.00,
                memberDiscount: 25.0,
                amenities: ["Overwater Villas", "Underwater Restaurant", "Dive Center", "Wellness Retreat"],
                imageUrl: "hotel_aurora",
                description: "Float above crystal waters in our bio-luminescent overwater villas. Includes exclusive access to coral regeneration experiences.",
                partnerBenefit: "All meals included + spa treatments"
            ),
            Hotel(
                id: "h4",
                name: "Cyber Tokyo Imperial",
                location: "Tokyo, Shibuya",
                rating: 4.7,
                pricePerNight: 749.00,
                memberDiscount: 18.0,
                amenities: ["Robot Staff", "Virtual Reality Lounge", "Omakase Restaurant", "Tech Hub"],
                imageUrl: "hotel_tokyo",
                description: "Where tradition meets innovation. Experience Japanese hospitality enhanced by cutting-edge technology in the neon heart of Tokyo.",
                partnerBenefit: "Cultural tour + kaiseki dinner"
            ),
            Hotel(
                id: "h5",
                name: "Stellar Mountain Lodge",
                location: "Swiss Alps, Zermatt",
                rating: 4.8,
                pricePerNight: 999.00,
                memberDiscount: 22.0,
                amenities: ["Ski-in/Ski-out", "Alpine Spa", "Observatory", "Gourmet Dining"],
                imageUrl: "hotel_alpine",
                description: "Perched at 3000m altitude, witness the cosmos through our quantum telescope while enjoying thermal springs heated by geothermal cores.",
                partnerBenefit: "Ski pass + equipment rental"
            )
        ]
    }

    private func loadEvents() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        events = [
            Event(
                id: "e1",
                title: "Synthwave Symphony Orchestra",
                category: .concert,
                venue: "Quantum Hall, Los Angeles",
                date: dateFormatter.date(from: "2025-12-20")!,
                priceRange: "$150 - $450",
                imageUrl: "event_symphony",
                description: "Experience classical music reimagined through holographic projections and quantum acoustics. The orchestra performs with AI-enhanced instruments.",
                exclusiveAccess: true
            ),
            Event(
                id: "e2",
                title: "Champions League Final",
                category: .sports,
                venue: "Neo Arena, London",
                date: dateFormatter.date(from: "2025-12-28")!,
                priceRange: "$300 - $2500",
                imageUrl: "event_football",
                description: "Witness football's greatest spectacle in an arena featuring augmented reality overlays and 360-degree immersive viewing.",
                exclusiveAccess: true
            ),
            Event(
                id: "e3",
                title: "Holographic Hamilton",
                category: .theater,
                venue: "Broadway Nexus Theater",
                date: dateFormatter.date(from: "2025-12-18")!,
                priceRange: "$200 - $850",
                imageUrl: "event_theater",
                description: "The revolutionary musical meets revolutionary technology. Watch history come alive through time-bending holographic performances.",
                exclusiveAccess: false
            ),
            Event(
                id: "e4",
                title: "Neon Dreams Music Festival",
                category: .festival,
                venue: "Virtual Desert, Nevada",
                date: dateFormatter.date(from: "2026-01-15")!,
                priceRange: "$400 - $1200",
                imageUrl: "event_festival",
                description: "Three days of electronic music in a bio-dome environment. Features 50+ artists, interactive art installations, and neural-sync experiences.",
                exclusiveAccess: true
            ),
            Event(
                id: "e5",
                title: "F1 Cyber Grand Prix",
                category: .sports,
                venue: "Monaco Circuit",
                date: dateFormatter.date(from: "2025-12-25")!,
                priceRange: "$500 - $5000",
                imageUrl: "event_racing",
                description: "Premium paddock access to the most glamorous race on the calendar. Includes yacht party and driver meet-and-greet.",
                exclusiveAccess: true
            ),
            Event(
                id: "e6",
                title: "Quantum Jazz Nights",
                category: .concert,
                venue: "Blue Note Nexus, New York",
                date: dateFormatter.date(from: "2025-12-22")!,
                priceRange: "$80 - $200",
                imageUrl: "event_jazz",
                description: "Intimate performances by legendary jazz musicians enhanced by real-time AI improvisation and atmospheric projections.",
                exclusiveAccess: false
            )
        ]
    }

    private func loadOffers() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"

        offers = [
            Offer(
                id: "o1",
                merchant: "Nobu Nexus",
                title: "Premium Omakase Experience",
                category: .dining,
                discount: "30% off + complimentary sake pairing",
                cashbackPercent: 8.0,
                validUntil: dateFormatter.date(from: "2026-01-31")!,
                imageUrl: "offer_nobu",
                terms: "Valid for dinner service. Reservation required 48 hours in advance.",
                exclusiveTier: .premium
            ),
            Offer(
                id: "o2",
                merchant: "Stellar Fashion House",
                title: "Exclusive Collection Access",
                category: .shopping,
                discount: "40% off luxury apparel",
                cashbackPercent: 12.0,
                validUntil: dateFormatter.date(from: "2026-02-14")!,
                imageUrl: "offer_fashion",
                terms: "Online and in-store. Cannot be combined with other offers.",
                exclusiveTier: .elite
            ),
            Offer(
                id: "o3",
                merchant: "AeroLux Airlines",
                title: "Business Class Upgrade",
                category: .travel,
                discount: "50% off upgrade + lounge access",
                cashbackPercent: 5.0,
                validUntil: dateFormatter.date(from: "2026-03-31")!,
                imageUrl: "offer_airline",
                terms: "Valid on international flights. Subject to availability.",
                exclusiveTier: nil
            ),
            Offer(
                id: "o4",
                merchant: "Quantum Spa Collective",
                title: "Wellness Retreat Package",
                category: .wellness,
                discount: "35% off spa services",
                cashbackPercent: 10.0,
                validUntil: dateFormatter.date(from: "2026-01-15")!,
                imageUrl: "offer_spa",
                terms: "Includes massage, facial, and thermal bath access.",
                exclusiveTier: .premium
            ),
            Offer(
                id: "o5",
                merchant: "Cinema Nexus",
                title: "VIP Movie Experience",
                category: .entertainment,
                discount: "Buy 1 Get 1 Free + premium seats",
                cashbackPercent: 15.0,
                validUntil: dateFormatter.date(from: "2026-01-31")!,
                imageUrl: "offer_cinema",
                terms: "Valid for all shows. Includes complimentary concessions.",
                exclusiveTier: nil
            ),
            Offer(
                id: "o6",
                merchant: "Le Bernardin Quantum",
                title: "Michelin 3-Star Dinner",
                category: .dining,
                discount: "25% off tasting menu",
                cashbackPercent: 10.0,
                validUntil: dateFormatter.date(from: "2026-02-28")!,
                imageUrl: "offer_finedining",
                terms: "Prix fixe menu only. Wine pairing available.",
                exclusiveTier: .elite
            ),
            Offer(
                id: "o7",
                merchant: "Tech Nexus Store",
                title: "Latest Gadgets & Electronics",
                category: .shopping,
                discount: "20% off all products",
                cashbackPercent: 6.0,
                validUntil: dateFormatter.date(from: "2026-01-20")!,
                imageUrl: "offer_tech",
                terms: "Excludes limited editions. Free shipping included.",
                exclusiveTier: nil
            )
        ]
    }

    private func loadTravelPackages() {
        travelPackages = [
            TravelPackage(
                id: "t1",
                destination: "Quantum Paris Experience",
                duration: "5 Days / 4 Nights",
                price: 3499.00,
                includes: ["5-Star Hotel", "Private Tours", "Michelin Dining", "Museum Access", "Seine River Cruise"],
                imageUrl: "travel_paris",
                description: "Experience the City of Light enhanced by holographic historical recreations. Walk through time at the Louvre with AR guides.",
                featured: true
            ),
            TravelPackage(
                id: "t2",
                destination: "Cyber Dubai Adventure",
                duration: "7 Days / 6 Nights",
                price: 4999.00,
                includes: ["Burj Khalifa Suite", "Desert Safari", "Yacht Charter", "Shopping Spree", "Spa Access"],
                imageUrl: "travel_dubai",
                description: "Luxury meets innovation in the world's most futuristic city. Includes anti-gravity experiences and rooftop dining.",
                featured: true
            ),
            TravelPackage(
                id: "t3",
                destination: "Bali Wellness Retreat",
                duration: "10 Days / 9 Nights",
                price: 2999.00,
                includes: ["Beach Villa", "Daily Yoga", "Spa Treatments", "Cooking Classes", "Island Tours"],
                imageUrl: "travel_bali",
                description: "Rejuvenate in paradise with bio-enhanced wellness programs and traditional Balinese healing ceremonies.",
                featured: false
            ),
            TravelPackage(
                id: "t4",
                destination: "Antarctic Expedition",
                duration: "12 Days / 11 Nights",
                price: 12999.00,
                includes: ["Ice Breaker Cruise", "Research Station Tour", "Wildlife Encounters", "Gourmet Meals", "Expert Guides"],
                imageUrl: "travel_antarctica",
                description: "Journey to Earth's last frontier aboard a luxury expedition vessel. Witness climate research stations and penguin colonies.",
                featured: true
            )
        ]
    }

    private func loadConciergeHistory() {
        conciergeMessages = [
            ConciergeMessage(
                id: "m1",
                content: "Good evening! I'm your personal concierge assistant. How may I elevate your experience today?",
                isFromUser: false,
                timestamp: Date().addingTimeInterval(-3600)
            )
        ]
    }

    // MARK: - Hotel Methods

    var filteredHotels: [Hotel] {
        if searchQuery.isEmpty {
            return hotels
        }
        return hotels.filter {
            $0.name.localizedCaseInsensitiveContains(searchQuery) ||
            $0.location.localizedCaseInsensitiveContains(searchQuery)
        }
    }

    func calculateDiscountedPrice(hotel: Hotel) -> Double {
        hotel.pricePerNight * (1 - hotel.memberDiscount / 100)
    }

    func bookHotel(_ hotel: Hotel, checkIn: Date, checkOut: Date, guests: Int) {
        isLoading = true
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.isLoading = false
            // Handle booking confirmation
        }
    }

    // MARK: - Event Methods

    var filteredEvents: [Event] {
        var filtered = events

        if let category = selectedEventCategory {
            filtered = filtered.filter { $0.category == category }
        }

        if !searchQuery.isEmpty {
            filtered = filtered.filter {
                $0.title.localizedCaseInsensitiveContains(searchQuery) ||
                $0.venue.localizedCaseInsensitiveContains(searchQuery)
            }
        }

        return filtered.sorted { $0.date < $1.date }
    }

    func purchaseTickets(for event: Event, quantity: Int, seatCategory: String) {
        isLoading = true
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) { [weak self] in
            self?.isLoading = false
            // Handle ticket purchase
        }
    }

    // MARK: - Offer Methods

    var filteredOffers: [Offer] {
        var filtered = offers

        if let category = selectedOfferCategory {
            filtered = filtered.filter { $0.category == category }
        }

        // Filter by user tier
        filtered = filtered.filter {
            guard let exclusiveTier = $0.exclusiveTier else { return true }
            return tierLevel(userTier) >= tierLevel(exclusiveTier)
        }

        if !searchQuery.isEmpty {
            filtered = filtered.filter {
                $0.merchant.localizedCaseInsensitiveContains(searchQuery) ||
                $0.title.localizedCaseInsensitiveContains(searchQuery)
            }
        }

        return filtered.sorted { $0.cashbackPercent > $1.cashbackPercent }
    }

    private func tierLevel(_ tier: MemberTier) -> Int {
        switch tier {
        case .standard: return 1
        case .premium: return 2
        case .elite: return 3
        }
    }

    func redeemOffer(_ offer: Offer) {
        isLoading = true
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
            // Handle offer redemption
        }
    }

    // MARK: - Concierge Methods

    func sendConciergeMessage(_ message: String) {
        let userMessage = ConciergeMessage(
            id: UUID().uuidString,
            content: message,
            isFromUser: true,
            timestamp: Date()
        )
        conciergeMessages.append(userMessage)

        // Simulate AI response
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            let response = self?.generateConciergeResponse(to: message) ?? "I'll look into that for you right away."
            let assistantMessage = ConciergeMessage(
                id: UUID().uuidString,
                content: response,
                isFromUser: false,
                timestamp: Date()
            )
            self?.conciergeMessages.append(assistantMessage)
        }
    }

    private func generateConciergeResponse(to message: String) -> String {
        let lowercased = message.lowercased()

        if lowercased.contains("restaurant") || lowercased.contains("dinner") || lowercased.contains("reservation") {
            return "Excellent choice! I can help you secure a reservation at our partner restaurants. What type of cuisine are you interested in, and do you have a preferred date and time?"
        } else if lowercased.contains("hotel") || lowercased.contains("accommodation") {
            return "I'd be delighted to arrange your accommodation. Our partner hotels offer exclusive member rates with complimentary upgrades. Which destination are you considering?"
        } else if lowercased.contains("ticket") || lowercased.contains("event") || lowercased.contains("concert") {
            return "We have access to premium seating for exclusive events. Would you like me to show you upcoming concerts, sports events, or theater performances?"
        } else if lowercased.contains("travel") || lowercased.contains("flight") {
            return "I can assist with comprehensive travel arrangements including flights, accommodations, and experiences. Where would you like to go, and when are you planning to travel?"
        } else {
            return "I'm here to assist with any request, from dining reservations to travel arrangements. As a Premium member, you have access to our full concierge services. What can I help you with today?"
        }
    }

    func submitConciergeRequest(_ request: SimpleConciergeRequest) {
        isLoading = true
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.isLoading = false
            let confirmationMessage = ConciergeMessage(
                id: UUID().uuidString,
                content: "Your \(request.type.rawValue) request has been received with \(request.priority.rawValue) priority. I'll get back to you within 15 minutes with options.",
                isFromUser: false,
                timestamp: Date()
            )
            self?.conciergeMessages.append(confirmationMessage)
        }
    }
}
