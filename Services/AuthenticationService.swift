//
//  AuthenticationService.swift
//  NexusBank
//
//  Face ID/Touch ID Authentication Service
//  Production-ready biometric authentication with fallback support
//

import Foundation
import LocalAuthentication

/// Errors that can occur during biometric authentication
enum BiometricAuthError: LocalizedError {
    case notAvailable
    case notEnrolled
    case lockout
    case userCancel
    case userFallback
    case systemCancel
    case passcodeNotSet
    case biometryNotAvailable
    case authenticationFailed
    case invalidContext
    case unknown(Error)

    var errorDescription: String? {
        switch self {
        case .notAvailable:
            return "Biometric authentication is not available on this device"
        case .notEnrolled:
            return "No biometric authentication is enrolled. Please set up Face ID or Touch ID in Settings"
        case .lockout:
            return "Biometric authentication is locked. Please try again later or use your passcode"
        case .userCancel:
            return "Authentication was cancelled"
        case .userFallback:
            return "User chose to use fallback authentication"
        case .systemCancel:
            return "Authentication was cancelled by the system"
        case .passcodeNotSet:
            return "Device passcode is not set. Please set a passcode in Settings"
        case .biometryNotAvailable:
            return "Biometric authentication is not available"
        case .authenticationFailed:
            return "Authentication failed. Please try again"
        case .invalidContext:
            return "Invalid authentication context"
        case .unknown(let error):
            return "Authentication error: \(error.localizedDescription)"
        }
    }
}

/// Type of biometric authentication available
enum BiometricType {
    case none
    case touchID
    case faceID
    case opticID

    var displayName: String {
        switch self {
        case .none:
            return "None"
        case .touchID:
            return "Touch ID"
        case .faceID:
            return "Face ID"
        case .opticID:
            return "Optic ID"
        }
    }

    var icon: String {
        switch self {
        case .none:
            return "lock.fill"
        case .touchID:
            return "touchid"
        case .faceID:
            return "faceid"
        case .opticID:
            return "opticid"
        }
    }
}

/// Authentication result
struct AuthenticationResult {
    let success: Bool
    let error: BiometricAuthError?
    let usedFallback: Bool

    static func success() -> AuthenticationResult {
        AuthenticationResult(success: true, error: nil, usedFallback: false)
    }

    static func failure(_ error: BiometricAuthError) -> AuthenticationResult {
        AuthenticationResult(success: false, error: error, usedFallback: false)
    }

    static func fallback() -> AuthenticationResult {
        AuthenticationResult(success: false, error: .userFallback, usedFallback: true)
    }
}

/// Service for handling biometric authentication (Face ID/Touch ID)
@available(iOS 16.0, *)
actor AuthenticationService {

    // MARK: - Properties

    private let context: LAContext
    private let keychainService: KeychainService

    // MARK: - Initialization

    init(keychainService: KeychainService = KeychainService()) {
        self.context = LAContext()
        self.keychainService = keychainService
        // Configure context directly in init since it's nonisolated
        context.localizedCancelTitle = "Cancel"
        context.localizedFallbackTitle = "Use Passcode"
    }

    // MARK: - Biometric Availability

    /// Check if biometric authentication is available
    func isBiometricAvailable() -> Bool {
        var error: NSError?
        let available = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        return available
    }

    /// Get the type of biometric authentication available
    func biometricType() -> BiometricType {
        guard isBiometricAvailable() else {
            return .none
        }

        switch context.biometryType {
        case .none:
            return .none
        case .touchID:
            return .touchID
        case .faceID:
            return .faceID
        case .opticID:
            if #available(iOS 17.0, *) {
                return .opticID
            }
            return .none
        @unknown default:
            return .none
        }
    }

    /// Check if device has passcode set
    func hasDevicePasscode() -> Bool {
        var error: NSError?
        return context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    }

    /// Detailed biometric status check
    func getBiometricStatus() -> (available: Bool, type: BiometricType, error: BiometricAuthError?) {
        var nsError: NSError?
        let canEvaluate = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &nsError)

        if canEvaluate {
            return (true, biometricType(), nil)
        }

        guard let error = nsError else {
            return (false, .none, .unknown(NSError(domain: "BiometricAuth", code: -1)))
        }

        let biometricError: BiometricAuthError

        switch error.code {
        case LAError.biometryNotAvailable.rawValue:
            biometricError = .biometryNotAvailable
        case LAError.biometryNotEnrolled.rawValue:
            biometricError = .notEnrolled
        case LAError.passcodeNotSet.rawValue:
            biometricError = .passcodeNotSet
        case LAError.biometryLockout.rawValue:
            biometricError = .lockout
        default:
            biometricError = .unknown(error)
        }

        return (false, .none, biometricError)
    }

    // MARK: - Authentication

    /// Authenticate user with biometrics (Face ID/Touch ID)
    func authenticateWithBiometrics(reason: String = "Authenticate to access your account") async -> AuthenticationResult {
        // Create a fresh context for each authentication attempt
        let authContext = LAContext()
        authContext.localizedCancelTitle = "Cancel"
        authContext.localizedFallbackTitle = "Use Passcode"

        // Check availability first
        var error: NSError?
        guard authContext.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            if let authError = error {
                return AuthenticationResult.failure(mapLAError(authError))
            }
            return AuthenticationResult.failure(.notAvailable)
        }

        do {
            let success = try await authContext.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: reason
            )

            if success {
                // Log successful authentication
                await logAuthenticationEvent(success: true, method: biometricType().displayName)
                return AuthenticationResult.success()
            } else {
                return AuthenticationResult.failure(.authenticationFailed)
            }
        } catch let error as LAError {
            await logAuthenticationEvent(success: false, method: biometricType().displayName, error: error)
            return AuthenticationResult.failure(mapLAError(error as NSError))
        } catch {
            return AuthenticationResult.failure(.unknown(error))
        }
    }

    /// Authenticate with device passcode as fallback
    func authenticateWithPasscode(reason: String = "Enter your device passcode") async -> AuthenticationResult {
        let authContext = LAContext()
        authContext.localizedCancelTitle = "Cancel"

        guard authContext.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else {
            return AuthenticationResult.failure(.passcodeNotSet)
        }

        do {
            let success = try await authContext.evaluatePolicy(
                .deviceOwnerAuthentication,
                localizedReason: reason
            )

            if success {
                await logAuthenticationEvent(success: true, method: "Passcode")
                return AuthenticationResult.success()
            } else {
                return AuthenticationResult.failure(.authenticationFailed)
            }
        } catch let error as LAError {
            await logAuthenticationEvent(success: false, method: "Passcode", error: error)
            return AuthenticationResult.failure(mapLAError(error as NSError))
        } catch {
            return AuthenticationResult.failure(.unknown(error))
        }
    }

    /// Authenticate with automatic fallback to passcode if biometrics fail
    func authenticateWithFallback(reason: String = "Authenticate to access your account") async -> AuthenticationResult {
        let biometricResult = await authenticateWithBiometrics(reason: reason)

        if biometricResult.success {
            return biometricResult
        }

        // Check if we should fallback to passcode
        if let error = biometricResult.error {
            switch error {
            case .userFallback, .lockout, .authenticationFailed:
                // User explicitly chose fallback or biometrics are locked
                return await authenticateWithPasscode(reason: "Enter your passcode to continue")
            case .userCancel, .systemCancel:
                // Don't fallback if user cancelled
                return biometricResult
            default:
                // For other errors, offer passcode as option
                return biometricResult
            }
        }

        return biometricResult
    }

    // MARK: - Session Management

    /// Invalidate current authentication context
    func invalidateContext() {
        context.invalidate()
    }

    /// Check if biometric database has changed (user added/removed biometrics)
    func hasBiometricDatabaseChanged() -> Bool {
        // Check if the biometric database has been modified
        // This helps detect if Face ID/Touch ID data has changed
        let currentData = context.evaluatedPolicyDomainState

        // Store and compare with previously saved state
        if let savedData = try? keychainService.retrieveData(forKey: "biometric_domain_state") {
            return currentData != savedData
        }

        // Save current state for future comparison
        if let currentData = currentData {
            try? keychainService.saveData(currentData, forKey: "biometric_domain_state")
        }

        return false
    }

    // MARK: - Helper Methods

    /// Map LAError to BiometricAuthError
    private func mapLAError(_ error: NSError) -> BiometricAuthError {
        guard let laError = LAError.Code(rawValue: error.code) else {
            return .unknown(error)
        }

        switch laError {
        case .authenticationFailed:
            return .authenticationFailed
        case .userCancel:
            return .userCancel
        case .userFallback:
            return .userFallback
        case .systemCancel:
            return .systemCancel
        case .passcodeNotSet:
            return .passcodeNotSet
        case .biometryNotAvailable:
            return .biometryNotAvailable
        case .biometryNotEnrolled:
            return .notEnrolled
        case .biometryLockout:
            return .lockout
        case .invalidContext:
            return .invalidContext
        default:
            return .unknown(error)
        }
    }

    /// Log authentication events for security monitoring
    private func logAuthenticationEvent(success: Bool, method: String, error: Error? = nil) async {
        let timestamp = Date()
        let event: [String: Any] = [
            "timestamp": timestamp.ISO8601Format(),
            "success": success,
            "method": method,
            "error": error?.localizedDescription ?? "none"
        ]

        // In production, send to analytics/security monitoring service
        #if DEBUG
        print("🔐 Auth Event: \(event)")
        #endif

        // Store recent authentication attempts in keychain for security monitoring
        var attempts = (try? await getRecentAuthAttempts()) ?? []
        attempts.append(event as [String : Any])

        // Keep only last 10 attempts
        if attempts.count > 10 {
            attempts = Array(attempts.suffix(10))
        }

        try? await saveRecentAuthAttempts(attempts)
    }

    private func getRecentAuthAttempts() async throws -> [[String: Any]] {
        guard let data = try? keychainService.retrieveData(forKey: "recent_auth_attempts"),
              let attempts = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else {
            return []
        }
        return attempts
    }

    private func saveRecentAuthAttempts(_ attempts: [[String: Any]]) async throws {
        let data = try JSONSerialization.data(withJSONObject: attempts)
        try keychainService.saveData(data, forKey: "recent_auth_attempts")
    }
}

// MARK: - Extensions

extension BiometricType: Equatable {}
extension BiometricAuthError: Equatable {
    static func == (lhs: BiometricAuthError, rhs: BiometricAuthError) -> Bool {
        switch (lhs, rhs) {
        case (.notAvailable, .notAvailable),
             (.notEnrolled, .notEnrolled),
             (.lockout, .lockout),
             (.userCancel, .userCancel),
             (.userFallback, .userFallback),
             (.systemCancel, .systemCancel),
             (.passcodeNotSet, .passcodeNotSet),
             (.biometryNotAvailable, .biometryNotAvailable),
             (.authenticationFailed, .authenticationFailed),
             (.invalidContext, .invalidContext):
            return true
        case (.unknown(let lhsError), .unknown(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        default:
            return false
        }
    }
}
