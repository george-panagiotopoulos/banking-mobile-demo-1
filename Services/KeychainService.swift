//
//  KeychainService.swift
//  NexusBank
//
//  Secure Keychain Storage Service
//  Production-ready credential storage with encryption and access control
//

import Foundation
import Security

/// Errors that can occur during keychain operations
enum KeychainError: LocalizedError {
    case duplicateItem
    case itemNotFound
    case invalidData
    case unexpectedStatus(OSStatus)
    case unableToEncode
    case unableToDecode
    case accessDenied
    case dataConversionFailed

    var errorDescription: String? {
        switch self {
        case .duplicateItem:
            return "An item with this key already exists in the keychain"
        case .itemNotFound:
            return "The requested item was not found in the keychain"
        case .invalidData:
            return "The data format is invalid"
        case .unexpectedStatus(let status):
            return "Keychain error with status code: \(status)"
        case .unableToEncode:
            return "Unable to encode data for keychain storage"
        case .unableToDecode:
            return "Unable to decode data from keychain"
        case .accessDenied:
            return "Access to keychain item was denied"
        case .dataConversionFailed:
            return "Failed to convert data to required format"
        }
    }
}

/// Keychain accessibility options
enum KeychainAccessibility {
    case whenUnlocked
    case afterFirstUnlock
    case whenUnlockedThisDeviceOnly
    case afterFirstUnlockThisDeviceOnly
    case whenPasscodeSetThisDeviceOnly

    var cfValue: CFString {
        switch self {
        case .whenUnlocked:
            return kSecAttrAccessibleWhenUnlocked
        case .afterFirstUnlock:
            return kSecAttrAccessibleAfterFirstUnlock
        case .whenUnlockedThisDeviceOnly:
            return kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        case .afterFirstUnlockThisDeviceOnly:
            return kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        case .whenPasscodeSetThisDeviceOnly:
            return kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly
        }
    }
}

/// Service for secure keychain storage operations
final class KeychainService {

    // MARK: - Properties

    private let serviceName: String
    private let accessGroup: String?
    private let defaultAccessibility: KeychainAccessibility

    // MARK: - Initialization

    /// Initialize keychain service
    /// - Parameters:
    ///   - serviceName: Unique service identifier (typically bundle ID)
    ///   - accessGroup: Keychain access group for sharing between apps
    ///   - accessibility: Default accessibility level for stored items
    init(
        serviceName: String = Bundle.main.bundleIdentifier ?? "com.nexusbank.app",
        accessGroup: String? = nil,
        accessibility: KeychainAccessibility = .whenUnlockedThisDeviceOnly
    ) {
        self.serviceName = serviceName
        self.accessGroup = accessGroup
        self.defaultAccessibility = accessibility
    }

    // MARK: - Generic Data Storage

    /// Save data to keychain
    func saveData(
        _ data: Data,
        forKey key: String,
        accessibility: KeychainAccessibility? = nil,
        requireBiometric: Bool = false
    ) throws {
        // Delete existing item if present
        try? deleteData(forKey: key)

        var query = baseQuery(forKey: key)
        query[kSecValueData] = data
        query[kSecAttrAccessible] = (accessibility ?? defaultAccessibility).cfValue

        // Add biometric protection if requested
        if requireBiometric {
            query[kSecAttrAccessControl] = try createAccessControl(
                accessibility: accessibility ?? defaultAccessibility,
                requireBiometric: true
            )
        }

        let status = SecItemAdd(query as CFDictionary, nil)

        guard status == errSecSuccess else {
            throw mapKeychainError(status)
        }
    }

    /// Retrieve data from keychain
    func retrieveData(forKey key: String) throws -> Data {
        var query = baseQuery(forKey: key)
        query[kSecReturnData] = true
        query[kSecMatchLimit] = kSecMatchLimitOne

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess else {
            throw mapKeychainError(status)
        }

        guard let data = result as? Data else {
            throw KeychainError.invalidData
        }

        return data
    }

    /// Update existing data in keychain
    func updateData(
        _ data: Data,
        forKey key: String,
        accessibility: KeychainAccessibility? = nil
    ) throws {
        let query = baseQuery(forKey: key)

        var attributesToUpdate: [CFString: Any] = [
            kSecValueData: data
        ]

        if let accessibility = accessibility {
            attributesToUpdate[kSecAttrAccessible] = accessibility.cfValue
        }

        let status = SecItemUpdate(
            query as CFDictionary,
            attributesToUpdate as CFDictionary
        )

        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                // Item doesn't exist, create it
                try saveData(data, forKey: key, accessibility: accessibility)
                return
            } else {
                throw mapKeychainError(status)
            }
        }
    }

    /// Delete data from keychain
    func deleteData(forKey key: String) throws {
        let query = baseQuery(forKey: key)
        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw mapKeychainError(status)
        }
    }

    /// Check if key exists in keychain
    func exists(forKey key: String) -> Bool {
        var query = baseQuery(forKey: key)
        query[kSecReturnData] = false

        let status = SecItemCopyMatching(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    // MARK: - Codable Support

    /// Save Codable object to keychain
    func save<T: Codable>(
        _ object: T,
        forKey key: String,
        accessibility: KeychainAccessibility? = nil,
        requireBiometric: Bool = false
    ) throws {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601

        guard let data = try? encoder.encode(object) else {
            throw KeychainError.unableToEncode
        }

        try saveData(
            data,
            forKey: key,
            accessibility: accessibility,
            requireBiometric: requireBiometric
        )
    }

    /// Retrieve Codable object from keychain
    func retrieve<T: Codable>(forKey key: String, as type: T.Type) throws -> T {
        let data = try retrieveData(forKey: key)

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601

        guard let object = try? decoder.decode(type, from: data) else {
            throw KeychainError.unableToDecode
        }

        return object
    }

    // MARK: - String Support

    /// Save string to keychain
    func saveString(
        _ string: String,
        forKey key: String,
        accessibility: KeychainAccessibility? = nil,
        requireBiometric: Bool = false
    ) throws {
        guard let data = string.data(using: .utf8) else {
            throw KeychainError.dataConversionFailed
        }

        try saveData(
            data,
            forKey: key,
            accessibility: accessibility,
            requireBiometric: requireBiometric
        )
    }

    /// Retrieve string from keychain
    func retrieveString(forKey key: String) throws -> String {
        let data = try retrieveData(forKey: key)

        guard let string = String(data: data, encoding: .utf8) else {
            throw KeychainError.dataConversionFailed
        }

        return string
    }

    // MARK: - Credential Storage

    /// Save user credentials (username/password)
    func saveCredentials(
        username: String,
        password: String,
        accessibility: KeychainAccessibility = .whenUnlockedThisDeviceOnly,
        requireBiometric: Bool = true
    ) throws {
        // Save username
        try saveString(
            username,
            forKey: "user_username",
            accessibility: accessibility
        )

        // Save password with biometric protection
        try saveString(
            password,
            forKey: "user_password",
            accessibility: accessibility,
            requireBiometric: requireBiometric
        )
    }

    /// Retrieve user credentials
    func retrieveCredentials() throws -> (username: String, password: String) {
        let username = try retrieveString(forKey: "user_username")
        let password = try retrieveString(forKey: "user_password")
        return (username, password)
    }

    /// Delete user credentials
    func deleteCredentials() throws {
        try deleteData(forKey: "user_username")
        try deleteData(forKey: "user_password")
    }

    // MARK: - Token Storage

    /// Save authentication token
    func saveToken(
        _ token: String,
        forKey key: String = "auth_token",
        accessibility: KeychainAccessibility = .afterFirstUnlockThisDeviceOnly
    ) throws {
        try saveString(token, forKey: key, accessibility: accessibility)
    }

    /// Retrieve authentication token
    func retrieveToken(forKey key: String = "auth_token") throws -> String {
        try retrieveString(forKey: key)
    }

    /// Delete authentication token
    func deleteToken(forKey key: String = "auth_token") throws {
        try deleteData(forKey: key)
    }

    // MARK: - Bulk Operations

    /// Delete all keychain items for this service
    func deleteAll() throws {
        let query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: serviceName
        ]

        let status = SecItemDelete(query as CFDictionary)

        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw mapKeychainError(status)
        }
    }

    /// List all keys in keychain
    func allKeys() throws -> [String] {
        var query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: serviceName,
            kSecReturnAttributes: true,
            kSecMatchLimit: kSecMatchLimitAll
        ]

        if let accessGroup = accessGroup {
            query[kSecAttrAccessGroup] = accessGroup
        }

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess else {
            if status == errSecItemNotFound {
                return []
            }
            throw mapKeychainError(status)
        }

        guard let items = result as? [[CFString: Any]] else {
            return []
        }

        return items.compactMap { item in
            item[kSecAttrAccount] as? String
        }
    }

    // MARK: - Private Helpers

    /// Create base query dictionary
    private func baseQuery(forKey key: String) -> [CFString: Any] {
        var query: [CFString: Any] = [
            kSecClass: kSecClassGenericPassword,
            kSecAttrService: serviceName,
            kSecAttrAccount: key
        ]

        if let accessGroup = accessGroup {
            query[kSecAttrAccessGroup] = accessGroup
        }

        return query
    }

    /// Create access control for biometric protection
    private func createAccessControl(
        accessibility: KeychainAccessibility,
        requireBiometric: Bool
    ) throws -> SecAccessControl {
        var flags: SecAccessControlCreateFlags = []

        if requireBiometric {
            flags.insert(.biometryCurrentSet)
        }

        var error: Unmanaged<CFError>?
        guard let accessControl = SecAccessControlCreateWithFlags(
            kCFAllocatorDefault,
            accessibility.cfValue,
            flags,
            &error
        ) else {
            if let error = error?.takeRetainedValue() {
                throw error as Error
            }
            throw KeychainError.accessDenied
        }

        return accessControl
    }

    /// Map OSStatus to KeychainError
    private func mapKeychainError(_ status: OSStatus) -> KeychainError {
        switch status {
        case errSecDuplicateItem:
            return .duplicateItem
        case errSecItemNotFound:
            return .itemNotFound
        case errSecAuthFailed:
            return .accessDenied
        default:
            return .unexpectedStatus(status)
        }
    }
}

// MARK: - Convenience Extensions

extension KeychainService {
    /// Shared instance for app-wide use
    static let shared = KeychainService()
}
