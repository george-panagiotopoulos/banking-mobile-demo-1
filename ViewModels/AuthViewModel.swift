//
//  AuthViewModel.swift
//  NexusBank
//
//  Authentication ViewModel
//  Observable state management for authentication flows
//

import Foundation
import SwiftUI
import Combine

/// Authentication state
enum AuthState: Equatable {
    case unauthenticated
    case authenticating
    case authenticated(username: String)
    case biometricSetup
    case error(String)

    var isAuthenticated: Bool {
        if case .authenticated = self {
            return true
        }
        return false
    }
}

/// User authentication session
struct UserSession: Codable, Equatable {
    let username: String
    let userId: String
    let token: String
    let expiresAt: Date
    let biometricEnabled: Bool

    var isExpired: Bool {
        Date() > expiresAt
    }

    var remainingTime: TimeInterval {
        expiresAt.timeIntervalSince(Date())
    }
}

/// Authentication preferences
struct AuthPreferences: Codable {
    var biometricEnabled: Bool
    var rememberUsername: Bool
    var autoLockTimeout: TimeInterval // seconds
    var requireBiometricForTransactions: Bool

    static var `default`: AuthPreferences {
        AuthPreferences(
            biometricEnabled: false,
            rememberUsername: true,
            autoLockTimeout: 300, // 5 minutes
            requireBiometricForTransactions: true
        )
    }
}

/// Main authentication view model
@MainActor
final class AuthViewModel: ObservableObject {

    // MARK: - Published Properties

    @Published private(set) var authState: AuthState = .unauthenticated
    @Published private(set) var biometricType: BiometricType = .none
    @Published private(set) var biometricAvailable: Bool = false
    @Published private(set) var session: UserSession?
    @Published var preferences: AuthPreferences = .default

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var showBiometricPrompt: Bool = false

    // MARK: - Private Properties

    private let authService: AuthenticationService
    private let keychainService: KeychainService
    private var cancellables = Set<AnyCancellable>()
    private var sessionTimer: Timer?
    private var autoLockTimer: Timer?

    // MARK: - Initialization

    init(
        authService: AuthenticationService? = nil,
        keychainService: KeychainService = .shared
    ) {
        self.keychainService = keychainService

        // Initialize auth service asynchronously if not provided
        if let service = authService {
            self.authService = service
        } else {
            self.authService = AuthenticationService(keychainService: keychainService)
        }

        Task {
            await initialize()
        }
    }

    // MARK: - Initialization Methods

    private func initialize() async {
        await checkBiometricAvailability()
        await loadPreferences()
        await checkExistingSession()
        setupAutoLock()
    }

    /// Check biometric availability and type
    func checkBiometricAvailability() async {
        let status = await authService.getBiometricStatus()
        biometricAvailable = status.available
        biometricType = status.type

        if let error = status.error {
            print("⚠️ Biometric status: \(error.localizedDescription)")
        }
    }

    /// Load user preferences from keychain
    private func loadPreferences() async {
        if let prefs = try? keychainService.retrieve(
            forKey: "auth_preferences",
            as: AuthPreferences.self
        ) {
            preferences = prefs
        }
    }

    /// Save user preferences to keychain
    func savePreferences() async {
        do {
            try keychainService.save(preferences, forKey: "auth_preferences")
        } catch {
            print("⚠️ Failed to save preferences: \(error)")
        }
    }

    /// Check for existing valid session
    private func checkExistingSession() async {
        guard let storedSession = try? keychainService.retrieve(
            forKey: "user_session",
            as: UserSession.self
        ) else {
            return
        }

        if !storedSession.isExpired {
            session = storedSession
            authState = .authenticated(username: storedSession.username)
            startSessionTimer()
        } else {
            await clearSession()
        }
    }

    // MARK: - Authentication Methods

    /// Authenticate with biometrics
    func authenticateWithBiometrics() async {
        guard biometricAvailable else {
            errorMessage = "Biometric authentication is not available"
            return
        }

        isLoading = true
        authState = .authenticating

        let result = await authService.authenticateWithBiometrics(
            reason: "Authenticate to access your NexusBank account"
        )

        isLoading = false

        if result.success {
            await handleBiometricSuccess()
        } else if let error = result.error {
            await handleAuthError(error)
        }
    }

    /// Authenticate with username and password
    func authenticate(username: String, password: String) async {
        guard !username.isEmpty, !password.isEmpty else {
            errorMessage = "Please enter username and password"
            return
        }

        isLoading = true
        authState = .authenticating
        errorMessage = nil

        // Simulate API call (replace with actual backend authentication)
        do {
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second

            // In production, validate credentials with backend
            let isValid = await validateCredentials(username: username, password: password)

            if isValid {
                // Create session
                let session = UserSession(
                    username: username,
                    userId: UUID().uuidString,
                    token: generateToken(),
                    expiresAt: Date().addingTimeInterval(3600), // 1 hour
                    biometricEnabled: preferences.biometricEnabled
                )

                // Save session
                try keychainService.save(session, forKey: "user_session")

                // Save credentials for biometric auth if enabled
                if preferences.biometricEnabled {
                    try keychainService.saveCredentials(
                        username: username,
                        password: password,
                        requireBiometric: true
                    )
                }

                self.session = session
                authState = .authenticated(username: username)
                startSessionTimer()

            } else {
                errorMessage = "Invalid username or password"
                authState = .error("Invalid credentials")
            }

            isLoading = false

        } catch {
            isLoading = false
            errorMessage = "Authentication failed: \(error.localizedDescription)"
            authState = .error(error.localizedDescription)
        }
    }

    /// Handle successful biometric authentication
    private func handleBiometricSuccess() async {
        do {
            let credentials = try keychainService.retrieveCredentials()
            await authenticate(username: credentials.username, password: credentials.password)
        } catch {
            // No stored credentials - create demo session for first-time biometric login
            let demoSession = UserSession(
                username: "demo@nexusbank.com",
                userId: UUID().uuidString,
                token: generateToken(),
                expiresAt: Date().addingTimeInterval(3600), // 1 hour
                biometricEnabled: true
            )

            try? keychainService.save(demoSession, forKey: "user_session")
            self.session = demoSession
            authState = .authenticated(username: demoSession.username)
            startSessionTimer()
        }
    }

    /// Handle authentication errors
    private func handleAuthError(_ error: BiometricAuthError) async {
        switch error {
        case .userFallback:
            showBiometricPrompt = false
            authState = .unauthenticated
        case .userCancel:
            authState = .unauthenticated
        case .lockout:
            errorMessage = "Too many failed attempts. Please try again later."
            authState = .error(error.localizedDescription)
        default:
            errorMessage = error.localizedDescription
            authState = .error(error.localizedDescription)
        }
    }

    /// Validate credentials (mock - replace with actual API call)
    private func validateCredentials(username: String, password: String) async -> Bool {
        // Demo credentials: demo@nexusbank.com / Demo123!
        return (username == "demo@nexusbank.com" && password == "Demo123!") ||
               (username == "admin" && password == "admin123")
    }

    /// Generate authentication token (mock)
    private func generateToken() -> String {
        UUID().uuidString
    }

    // MARK: - Biometric Setup

    /// Enable biometric authentication
    func enableBiometric() async {
        guard biometricAvailable else {
            errorMessage = "Biometric authentication is not available on this device"
            return
        }

        // Request biometric authentication to confirm
        let result = await authService.authenticateWithBiometrics(
            reason: "Enable \(biometricType.displayName) for NexusBank"
        )

        if result.success {
            preferences.biometricEnabled = true
            await savePreferences()

            // Update session
            if var currentSession = session {
                currentSession = UserSession(
                    username: currentSession.username,
                    userId: currentSession.userId,
                    token: currentSession.token,
                    expiresAt: currentSession.expiresAt,
                    biometricEnabled: true
                )
                try? keychainService.save(currentSession, forKey: "user_session")
                session = currentSession
            }
        } else if let error = result.error {
            errorMessage = error.localizedDescription
        }
    }

    /// Disable biometric authentication
    func disableBiometric() async {
        preferences.biometricEnabled = false
        await savePreferences()

        // Clear stored credentials
        try? keychainService.deleteCredentials()

        // Update session
        if var currentSession = session {
            currentSession = UserSession(
                username: currentSession.username,
                userId: currentSession.userId,
                token: currentSession.token,
                expiresAt: currentSession.expiresAt,
                biometricEnabled: false
            )
            try? keychainService.save(currentSession, forKey: "user_session")
            session = currentSession
        }
    }

    // MARK: - Transaction Authentication

    /// Authenticate for sensitive transaction
    func authenticateForTransaction(amount: Decimal, reason: String) async -> Bool {
        guard preferences.requireBiometricForTransactions else {
            return true
        }

        guard biometricAvailable && preferences.biometricEnabled else {
            return true
        }

        let result = await authService.authenticateWithBiometrics(
            reason: reason
        )

        return result.success
    }

    // MARK: - Session Management

    /// Logout user
    func logout() async {
        await clearSession()
        authState = .unauthenticated
        stopSessionTimer()
        stopAutoLockTimer()
    }

    /// Clear session data
    private func clearSession() async {
        session = nil
        try? keychainService.deleteToken()
        try? keychainService.deleteData(forKey: "user_session")

        if !preferences.biometricEnabled {
            try? keychainService.deleteCredentials()
        }
    }

    /// Start session expiration timer
    private func startSessionTimer() {
        stopSessionTimer()

        guard let session = session else { return }

        sessionTimer = Timer.scheduledTimer(
            withTimeInterval: 60, // Check every minute
            repeats: true
        ) { [weak self] _ in
            Task { @MainActor in
                if session.isExpired {
                    await self?.handleSessionExpired()
                }
            }
        }
    }

    /// Stop session timer
    private func stopSessionTimer() {
        sessionTimer?.invalidate()
        sessionTimer = nil
    }

    /// Handle expired session
    private func handleSessionExpired() async {
        await logout()
        errorMessage = "Your session has expired. Please login again."
    }

    // MARK: - Auto-Lock

    /// Setup auto-lock timer
    private func setupAutoLock() {
        NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
            .sink { [weak self] _ in
                self?.startAutoLockTimer()
            }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.stopAutoLockTimer()
            }
            .store(in: &cancellables)
    }

    /// Start auto-lock timer when app goes to background
    private func startAutoLockTimer() {
        guard authState.isAuthenticated else { return }

        stopAutoLockTimer()

        autoLockTimer = Timer.scheduledTimer(
            withTimeInterval: preferences.autoLockTimeout,
            repeats: false
        ) { [weak self] _ in
            Task { @MainActor in
                await self?.handleAutoLock()
            }
        }
    }

    /// Stop auto-lock timer
    private func stopAutoLockTimer() {
        autoLockTimer?.invalidate()
        autoLockTimer = nil
    }

    /// Handle auto-lock triggered
    private func handleAutoLock() async {
        if preferences.biometricEnabled && biometricAvailable {
            showBiometricPrompt = true
            authState = .unauthenticated
        } else {
            await logout()
        }
    }

    // MARK: - Utility Methods

    /// Refresh biometric status (call when returning from Settings)
    func refreshBiometricStatus() async {
        await checkBiometricAvailability()

        // Check if biometric database changed
        let hasChanged = await authService.hasBiometricDatabaseChanged()
        if hasChanged && preferences.biometricEnabled {
            preferences.biometricEnabled = false
            await savePreferences()
            errorMessage = "Biometric authentication has been disabled due to changes in your biometric data"
        }
    }

    /// Reset error message
    func clearError() {
        errorMessage = nil
    }
}

// MARK: - Preview Helpers

#if DEBUG
extension AuthViewModel {
    static var preview: AuthViewModel {
        let vm = AuthViewModel()
        return vm
    }

    static var previewAuthenticated: AuthViewModel {
        let vm = AuthViewModel()
        vm.authState = .authenticated(username: "john.doe@nexusbank.com")
        vm.session = UserSession(
            username: "john.doe@nexusbank.com",
            userId: "123",
            token: "preview-token",
            expiresAt: Date().addingTimeInterval(3600),
            biometricEnabled: true
        )
        return vm
    }
}
#endif
