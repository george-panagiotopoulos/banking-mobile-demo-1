//
//  User.swift
//  NexusBank
//
//  Created on 2025-12-12.
//  Copyright © 2025 NexusBank. All rights reserved.
//

import Foundation
import SwiftUI

/// Represents the tier level of a banking customer
enum UserTier: String, Codable, CaseIterable {
    case retail = "Retail"
    case wealth = "Wealth"
    case privateBanking = "Private Banking"

    var displayName: String { rawValue }

    var color: Color {
        switch self {
        case .retail: return .blue
        case .wealth: return .purple
        case .privateBanking: return .gold
        }
    }

    var benefits: [String] {
        switch self {
        case .retail:
            return ["Standard Banking", "Mobile Banking", "Debit Cards", "Basic Support"]
        case .wealth:
            return ["Investment Advisory", "Premium Cards", "Priority Support", "Wealth Management", "Lifestyle Services"]
        case .privateBanking:
            return ["Dedicated Relationship Manager", "Bespoke Solutions", "Concierge Services", "Global Access", "Exclusive Events"]
        }
    }
}

/// User notification preferences
struct NotificationPreferences: Codable, Equatable {
    var pushNotifications: Bool
    var emailNotifications: Bool
    var smsNotifications: Bool
    var transactionAlerts: Bool
    var marketingCommunications: Bool
    var securityAlerts: Bool

    static let defaultPreferences = NotificationPreferences(
        pushNotifications: true,
        emailNotifications: true,
        smsNotifications: false,
        transactionAlerts: true,
        marketingCommunications: false,
        securityAlerts: true
    )
}

/// User privacy and security preferences
struct PrivacyPreferences: Codable, Equatable {
    var biometricAuthEnabled: Bool
    var twoFactorAuthEnabled: Bool
    var sessionTimeout: Int // minutes
    var shareDataForAnalytics: Bool

    static let defaultPreferences = PrivacyPreferences(
        biometricAuthEnabled: true,
        twoFactorAuthEnabled: true,
        sessionTimeout: 15,
        shareDataForAnalytics: false
    )
}

/// User display and accessibility preferences
struct DisplayPreferences: Codable, Equatable {
    var darkMode: Bool
    var fontSize: FontSize
    var language: String
    var currency: String

    enum FontSize: String, Codable {
        case small, medium, large, extraLarge
    }

    static let defaultPreferences = DisplayPreferences(
        darkMode: false,
        fontSize: .medium,
        language: "en",
        currency: "USD"
    )
}

/// Complete user preferences model
struct UserPreferences: Codable, Equatable {
    var notifications: NotificationPreferences
    var privacy: PrivacyPreferences
    var display: DisplayPreferences

    static let defaultPreferences = UserPreferences(
        notifications: .defaultPreferences,
        privacy: .defaultPreferences,
        display: .defaultPreferences
    )
}

/// Represents a banking customer/user
struct User: Identifiable, Codable, Equatable {
    let id: UUID
    var firstName: String
    var lastName: String
    var email: String
    var phoneNumber: String
    var dateOfBirth: Date
    var profileImageURL: String?
    var tier: UserTier
    var customerSince: Date
    var preferences: UserPreferences
    var address: Address?
    var kycVerified: Bool
    var lastLoginDate: Date?

    var fullName: String {
        "\(firstName) \(lastName)"
    }

    var initials: String {
        let firstInitial = firstName.prefix(1)
        let lastInitial = lastName.prefix(1)
        return "\(firstInitial)\(lastInitial)".uppercased()
    }

    var age: Int {
        Calendar.current.dateComponents([.year], from: dateOfBirth, to: Date()).year ?? 0
    }

    var membershipDuration: String {
        let components = Calendar.current.dateComponents([.year, .month], from: customerSince, to: Date())
        if let years = components.year, years > 0 {
            return "\(years) year\(years == 1 ? "" : "s")"
        } else if let months = components.month, months > 0 {
            return "\(months) month\(months == 1 ? "" : "s")"
        }
        return "New customer"
    }
}

/// User's address information
struct Address: Codable, Equatable {
    var street: String
    var city: String
    var state: String
    var postalCode: String
    var country: String

    var formattedAddress: String {
        "\(street)\n\(city), \(state) \(postalCode)\n\(country)"
    }
}

// MARK: - Color Extension for Gold
extension Color {
    static let gold = Color(red: 212/255, green: 175/255, blue: 55/255)
}

// MARK: - Sample Data
extension User {
    /// Sample retail banking customer
    static let sampleRetail = User(
        id: UUID(),
        firstName: "Alex",
        lastName: "Johnson",
        email: "alex.johnson@example.com",
        phoneNumber: "+1-555-0123",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -28, to: Date())!,
        profileImageURL: nil,
        tier: .retail,
        customerSince: Calendar.current.date(byAdding: .year, value: -2, to: Date())!,
        preferences: .defaultPreferences,
        address: Address(
            street: "123 Main Street",
            city: "New York",
            state: "NY",
            postalCode: "10001",
            country: "United States"
        ),
        kycVerified: true,
        lastLoginDate: Date()
    )

    /// Sample wealth management customer
    static let sampleWealth = User(
        id: UUID(),
        firstName: "Sarah",
        lastName: "Chen",
        email: "sarah.chen@example.com",
        phoneNumber: "+1-555-0456",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -42, to: Date())!,
        profileImageURL: nil,
        tier: .wealth,
        customerSince: Calendar.current.date(byAdding: .year, value: -5, to: Date())!,
        preferences: UserPreferences(
            notifications: NotificationPreferences(
                pushNotifications: true,
                emailNotifications: true,
                smsNotifications: true,
                transactionAlerts: true,
                marketingCommunications: true,
                securityAlerts: true
            ),
            privacy: .defaultPreferences,
            display: .defaultPreferences
        ),
        address: Address(
            street: "456 Park Avenue",
            city: "San Francisco",
            state: "CA",
            postalCode: "94102",
            country: "United States"
        ),
        kycVerified: true,
        lastLoginDate: Date()
    )

    /// Sample private banking customer
    static let samplePrivate = User(
        id: UUID(),
        firstName: "Marcus",
        lastName: "Wellington",
        email: "marcus.wellington@example.com",
        phoneNumber: "+44-20-7123-4567",
        dateOfBirth: Calendar.current.date(byAdding: .year, value: -55, to: Date())!,
        profileImageURL: nil,
        tier: .privateBanking,
        customerSince: Calendar.current.date(byAdding: .year, value: -12, to: Date())!,
        preferences: UserPreferences(
            notifications: NotificationPreferences(
                pushNotifications: true,
                emailNotifications: true,
                smsNotifications: true,
                transactionAlerts: true,
                marketingCommunications: false,
                securityAlerts: true
            ),
            privacy: PrivacyPreferences(
                biometricAuthEnabled: true,
                twoFactorAuthEnabled: true,
                sessionTimeout: 5,
                shareDataForAnalytics: false
            ),
            display: DisplayPreferences(
                darkMode: true,
                fontSize: .medium,
                language: "en",
                currency: "GBP"
            )
        ),
        address: Address(
            street: "10 Downing Street",
            city: "London",
            state: "Greater London",
            postalCode: "SW1A 2AA",
            country: "United Kingdom"
        ),
        kycVerified: true,
        lastLoginDate: Date()
    )

    /// Array of sample users for previews and testing
    static let sampleUsers = [sampleRetail, sampleWealth, samplePrivate]
}
