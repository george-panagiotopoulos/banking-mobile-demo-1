//
//  LifestyleService.swift
//  NexusBank
//
//  Created on 2025-12-12.
//  Copyright © 2025 NexusBank. All rights reserved.
//

import Foundation
import SwiftUI

/// Category of lifestyle service
enum ServiceCategory: String, Codable, CaseIterable {
    case travel = "Travel"
    case hotels = "Hotels"
    case dining = "Dining"
    case events = "Events"
    case entertainment = "Entertainment"
    case wellness = "Wellness & Spa"
    case shopping = "Shopping"
    case experiences = "Experiences"
    case concierge = "Concierge"

    var icon: String {
        switch self {
        case .travel: return "airplane"
        case .hotels: return "bed.double"
        case .dining: return "fork.knife"
        case .events: return "ticket"
        case .entertainment: return "tv"
        case .wellness: return "heart.circle"
        case .shopping: return "bag"
        case .experiences: return "star"
        case .concierge: return "person.crop.circle.badge.checkmark"
        }
    }

    var color: Color {
        switch self {
        case .travel: return .blue
        case .hotels: return .purple
        case .dining: return .orange
        case .events: return .pink
        case .entertainment: return .red
        case .wellness: return .green
        case .shopping: return .indigo
        case .experiences: return .yellow
        case .concierge: return .gold
        }
    }
}

/// Service tier availability
enum ServiceTier: String, Codable, CaseIterable {
    case retail = "Retail"
    case wealth = "Wealth"
    case privateBanking = "Private Banking"
    case exclusive = "Exclusive"

    var minimumTier: UserTier {
        switch self {
        case .retail: return .retail
        case .wealth: return .wealth
        case .privateBanking: return .privateBanking
        case .exclusive: return .privateBanking
        }
    }
}

/// Service booking status
enum BookingStatus: String, Codable {
    case available = "Available"
    case pending = "Pending"
    case confirmed = "Confirmed"
    case completed = "Completed"
    case cancelled = "Cancelled"

    var color: Color {
        switch self {
        case .available: return .green
        case .pending: return .orange
        case .confirmed: return .blue
        case .completed: return .gray
        case .cancelled: return .red
        }
    }

    var icon: String {
        switch self {
        case .available: return "checkmark.circle"
        case .pending: return "clock"
        case .confirmed: return "checkmark.seal"
        case .completed: return "checkmark.circle.fill"
        case .cancelled: return "xmark.circle"
        }
    }
}

/// Lifestyle service offer/promotion
struct ServiceOffer: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var description: String
    var category: ServiceCategory
    var discount: Decimal?
    var discountType: DiscountType
    var validFrom: Date
    var validUntil: Date
    var termsAndConditions: String?
    var requiredTier: ServiceTier

    enum DiscountType: String, Codable {
        case percentage = "Percentage"
        case fixed = "Fixed Amount"
        case special = "Special Offer"
    }

    var isActive: Bool {
        let now = Date()
        return now >= validFrom && now <= validUntil
    }

    var formattedDiscount: String {
        guard let discount = discount else { return "Special Offer" }
        switch discountType {
        case .percentage:
            return "\(NSDecimalNumber(decimal: discount).intValue)% OFF"
        case .fixed:
            return "$\(NSDecimalNumber(decimal: discount).intValue) OFF"
        case .special:
            return "Special Offer"
        }
    }

    var daysRemaining: Int {
        Calendar.current.dateComponents([.day], from: Date(), to: validUntil).day ?? 0
    }
}

/// Lifestyle service or experience
struct LifestyleService: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var description: String
    var category: ServiceCategory
    var provider: String
    var imageURL: String?
    var location: String?
    var rating: Double?
    var reviewCount: Int?
    var basePrice: Decimal
    var currency: Currency
    var requiredTier: ServiceTier
    var isExclusive: Bool
    var features: [String]
    var amenities: [String]?
    var availableFrom: Date?
    var availableTo: Date?
    var offers: [ServiceOffer]?
    var tags: [String]?

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: basePrice as NSDecimalNumber) ?? "0.00"
        return "\(currency.symbol)\(amount)"
    }

    var formattedRating: String {
        guard let rating = rating else { return "No ratings" }
        let stars = String(repeating: "★", count: Int(rating))
        let emptyStars = String(repeating: "☆", count: 5 - Int(rating))
        return "\(stars)\(emptyStars) (\(reviewCount ?? 0))"
    }

    var activeOffer: ServiceOffer? {
        offers?.first { $0.isActive }
    }

    var hasActiveOffer: Bool {
        activeOffer != nil
    }

    var isAvailableNow: Bool {
        let now = Date()
        if let from = availableFrom, let to = availableTo {
            return now >= from && now <= to
        }
        return true
    }
}

/// Lifestyle service booking
struct ServiceBooking: Identifiable, Codable, Equatable {
    let id: UUID
    var userId: UUID
    var serviceId: UUID
    var serviceName: String
    var category: ServiceCategory
    var bookingDate: Date
    var serviceDate: Date?
    var status: BookingStatus
    var totalAmount: Decimal
    var currency: Currency
    var confirmationNumber: String
    var guestCount: Int?
    var specialRequests: String?
    var cancellationDeadline: Date?
    var refundable: Bool
    var contactInfo: ContactInfo?

    struct ContactInfo: Codable, Equatable {
        var name: String
        var email: String
        var phone: String
    }

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: totalAmount as NSDecimalNumber) ?? "0.00"
        return "\(currency.symbol)\(amount)"
    }

    var canCancel: Bool {
        guard refundable, status == .confirmed || status == .pending else { return false }
        if let deadline = cancellationDeadline {
            return Date() < deadline
        }
        return true
    }

    var daysUntilService: Int? {
        guard let serviceDate = serviceDate else { return nil }
        return Calendar.current.dateComponents([.day], from: Date(), to: serviceDate).day
    }
}

/// Concierge request
struct ConciergeRequest: Identifiable, Codable, Equatable {
    let id: UUID
    var userId: UUID
    var category: ServiceCategory
    var title: String
    var description: String
    var priority: Priority
    var status: RequestStatus
    var createdDate: Date
    var dueDate: Date?
    var completedDate: Date?
    var assignedAgent: String?
    var estimatedCost: Decimal?
    var actualCost: Decimal?
    var currency: Currency
    var attachments: [String]? // URLs
    var notes: String?

    enum Priority: String, Codable {
        case low = "Low"
        case medium = "Medium"
        case high = "High"
        case urgent = "Urgent"

        var color: Color {
            switch self {
            case .low: return .gray
            case .medium: return .blue
            case .high: return .orange
            case .urgent: return .red
            }
        }
    }

    enum RequestStatus: String, Codable {
        case submitted = "Submitted"
        case inProgress = "In Progress"
        case completed = "Completed"
        case cancelled = "Cancelled"

        var color: Color {
            switch self {
            case .submitted: return .orange
            case .inProgress: return .blue
            case .completed: return .green
            case .cancelled: return .gray
            }
        }
    }

    var formattedCost: String? {
        guard let cost = actualCost ?? estimatedCost else { return nil }
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2

        let amount = formatter.string(from: cost as NSDecimalNumber) ?? "0.00"
        let prefix = actualCost != nil ? "" : "Est. "
        return "\(prefix)\(currency.symbol)\(amount)"
    }
}

// MARK: - Sample Data
extension LifestyleService {
    static let sampleHotel = LifestyleService(
        id: UUID(),
        name: "The Grand Palace Hotel",
        description: "5-star luxury hotel in the heart of Manhattan with stunning city views, world-class dining, and premium amenities.",
        category: .hotels,
        provider: "Luxury Hotels Collection",
        imageURL: nil,
        location: "New York, NY",
        rating: 4.8,
        reviewCount: 2847,
        basePrice: 450.00,
        currency: .usd,
        requiredTier: .wealth,
        isExclusive: false,
        features: ["24/7 Concierge", "Rooftop Pool", "Spa & Wellness Center", "Fine Dining Restaurant"],
        amenities: ["Free WiFi", "Airport Transfer", "Room Service", "Fitness Center", "Valet Parking"],
        availableFrom: Date(),
        availableTo: Calendar.current.date(byAdding: .year, value: 1, to: Date())!,
        offers: [
            ServiceOffer(
                id: UUID(),
                title: "Winter Special",
                description: "20% off all bookings for Wealth tier members",
                category: .hotels,
                discount: 20,
                discountType: .percentage,
                validFrom: Date(),
                validUntil: Calendar.current.date(byAdding: .month, value: 2, to: Date())!,
                termsAndConditions: "Valid for new bookings only. Cannot be combined with other offers.",
                requiredTier: .wealth
            )
        ],
        tags: ["luxury", "city-center", "business-travel", "romantic"]
    )

    static let sampleDining = LifestyleService(
        id: UUID(),
        name: "Michelin Star Experience",
        description: "Exclusive 7-course tasting menu by award-winning chef Marcus Chen. A culinary journey through modern Asian fusion cuisine.",
        category: .dining,
        provider: "Chen's Table",
        imageURL: nil,
        location: "San Francisco, CA",
        rating: 5.0,
        reviewCount: 458,
        basePrice: 285.00,
        currency: .usd,
        requiredTier: .privateBanking,
        isExclusive: true,
        features: ["Private Chef's Table", "Wine Pairing", "Personalized Menu", "Meet the Chef"],
        amenities: ["Valet Parking", "Private Dining Room", "Sommelier Service"],
        availableFrom: Date(),
        availableTo: nil,
        offers: nil,
        tags: ["michelin-star", "fine-dining", "asian-fusion", "exclusive"]
    )

    static let sampleTravel = LifestyleService(
        id: UUID(),
        name: "Private Jet to Caribbean",
        description: "Experience luxury travel with private jet service to your choice of Caribbean destinations. Includes VIP lounge access and personalized in-flight service.",
        category: .travel,
        provider: "Elite Air Travel",
        imageURL: nil,
        location: "Multiple Destinations",
        rating: 4.9,
        reviewCount: 125,
        basePrice: 15000.00,
        currency: .usd,
        requiredTier: .privateBanking,
        isExclusive: true,
        features: ["Private Terminal", "Customizable Itinerary", "Luxury Ground Transport", "Concierge Service"],
        amenities: ["Gourmet Catering", "Premium Beverages", "WiFi & Entertainment", "Dedicated Crew"],
        availableFrom: Date(),
        availableTo: Calendar.current.date(byAdding: .year, value: 1, to: Date())!,
        offers: nil,
        tags: ["private-jet", "luxury-travel", "caribbean", "exclusive"]
    )

    static let sampleEvent = LifestyleService(
        id: UUID(),
        name: "Broadway Premium Package",
        description: "Best seats in the house for the hottest Broadway shows, plus backstage access and meet-and-greet with the cast.",
        category: .events,
        provider: "Broadway Elite Access",
        imageURL: nil,
        location: "New York, NY",
        rating: 4.7,
        reviewCount: 892,
        basePrice: 550.00,
        currency: .usd,
        requiredTier: .wealth,
        isExclusive: false,
        features: ["Premium Orchestra Seats", "Backstage Tour", "Cast Meet & Greet", "Pre-Show Reception"],
        amenities: ["VIP Lounge Access", "Complimentary Drinks", "Exclusive Merchandise"],
        availableFrom: Date(),
        availableTo: Calendar.current.date(byAdding: .month, value: 6, to: Date())!,
        offers: [
            ServiceOffer(
                id: UUID(),
                title: "Holiday Special",
                description: "Book 2 shows, get 15% off total price",
                category: .events,
                discount: 15,
                discountType: .percentage,
                validFrom: Date(),
                validUntil: Calendar.current.date(byAdding: .month, value: 1, to: Date())!,
                termsAndConditions: "Valid for select shows. Subject to availability.",
                requiredTier: .wealth
            )
        ],
        tags: ["broadway", "theater", "entertainment", "nyc"]
    )

    static let sampleWellness = LifestyleService(
        id: UUID(),
        name: "Luxury Spa Retreat",
        description: "Full day spa experience including massage, facial, body treatment, and access to thermal facilities. Rejuvenate your mind and body.",
        category: .wellness,
        provider: "Serenity Wellness Spa",
        imageURL: nil,
        location: "Miami, FL",
        rating: 4.9,
        reviewCount: 1234,
        basePrice: 395.00,
        currency: .usd,
        requiredTier: .wealth,
        isExclusive: false,
        features: ["90-min Massage", "Customized Facial", "Body Scrub", "Thermal Suite Access"],
        amenities: ["Sauna", "Steam Room", "Relaxation Lounge", "Healthy Lunch", "Champagne"],
        availableFrom: Date(),
        availableTo: nil,
        offers: nil,
        tags: ["spa", "wellness", "relaxation", "luxury"]
    )

    static let sampleServices = [
        sampleHotel,
        sampleDining,
        sampleTravel,
        sampleEvent,
        sampleWellness
    ]
}

extension ServiceBooking {
    static let sampleBooking = ServiceBooking(
        id: UUID(),
        userId: User.sampleWealth.id,
        serviceId: LifestyleService.sampleHotel.id,
        serviceName: "The Grand Palace Hotel",
        category: .hotels,
        bookingDate: Date(),
        serviceDate: Calendar.current.date(byAdding: .day, value: 14, to: Date())!,
        status: .confirmed,
        totalAmount: 1350.00,
        currency: .usd,
        confirmationNumber: "GPH-\(UUID().uuidString.prefix(8))",
        guestCount: 2,
        specialRequests: "King bed, high floor, late checkout if possible",
        cancellationDeadline: Calendar.current.date(byAdding: .day, value: 7, to: Date())!,
        refundable: true,
        contactInfo: ServiceBooking.ContactInfo(
            name: "Sarah Chen",
            email: "sarah.chen@example.com",
            phone: "+1-555-0456"
        )
    )

    static let sampleBookings = [sampleBooking]
}

extension ConciergeRequest {
    static let sampleRequest = ConciergeRequest(
        id: UUID(),
        userId: User.samplePrivate.id,
        category: .travel,
        title: "European Summer Vacation Planning",
        description: "Looking for recommendations and bookings for a 3-week European tour including Paris, Rome, and Barcelona. Need luxury hotels, private tours, and fine dining reservations.",
        priority: .high,
        status: .inProgress,
        createdDate: Calendar.current.date(byAdding: .day, value: -2, to: Date())!,
        dueDate: Calendar.current.date(byAdding: .weekOfYear, value: 1, to: Date())!,
        completedDate: nil,
        assignedAgent: "James Anderson",
        estimatedCost: 45000.00,
        actualCost: nil,
        currency: .usd,
        attachments: nil,
        notes: "Client prefers boutique hotels and Michelin-starred restaurants. Budget is flexible for exceptional experiences."
    )

    static let sampleRequests = [sampleRequest]
}
