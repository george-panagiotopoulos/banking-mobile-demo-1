//
//  NexusBankApp.swift
//  NexusBank
//
//  Main application entry point
//

import SwiftUI

@main
struct NexusBankApp: App {
    @StateObject private var authViewModel = AuthViewModel()

    var body: some Scene {
        WindowGroup {
            ZStack {
                // Background gradient
                NexusTheme.Colors.primaryBackground
                    .ignoresSafeArea()

                if authViewModel.authState.isAuthenticated {
                    MainTabView()
                        .environmentObject(authViewModel)
                } else {
                    LoginView()
                        .environmentObject(authViewModel)
                }
            }
            .preferredColorScheme(.dark)
        }
    }
}
