//
//  Theme.swift
//  NexusBank
//
//  Futuristic sci-fi theme configuration
//

import SwiftUI

struct NexusTheme {

    // MARK: - Colors

    struct Colors {
        // Backgrounds
        static let primaryBackground = Color(hex: "0A0E1A")
        static let secondaryBackground = Color(hex: "1A1F35")
        static let cardBackground = Color(hex: "1E2436")
        static let cardBackgroundLight = Color(hex: "252B42")

        // Neon Accents
        static let neonCyan = Color(hex: "00F5FF")
        static let neonPurple = Color(hex: "8B5CF6")
        static let neonGreen = Color(hex: "10B981")
        static let neonPink = Color(hex: "EC4899")
        static let neonBlue = Color(hex: "3B82F6")

        // Gradients
        static let cyanPurpleGradient = LinearGradient(
            colors: [neonCyan, neonPurple],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let purplePinkGradient = LinearGradient(
            colors: [neonPurple, neonPink],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        static let greenCyanGradient = LinearGradient(
            colors: [neonGreen, neonCyan],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )

        // Text
        static let textPrimary = Color.white
        static let textSecondary = Color.white.opacity(0.7)
        static let textTertiary = Color.white.opacity(0.5)

        // Status
        static let success = neonGreen
        static let warning = Color(hex: "F59E0B")
        static let error = Color(hex: "EF4444")
    }

    // MARK: - Typography

    struct Typography {
        static let largeTitle = Font.system(size: 34, weight: .bold, design: .rounded)
        static let title1 = Font.system(size: 28, weight: .bold, design: .rounded)
        static let title2 = Font.system(size: 22, weight: .semibold, design: .rounded)
        static let title3 = Font.system(size: 20, weight: .semibold, design: .rounded)
        static let headline = Font.system(size: 17, weight: .semibold, design: .rounded)
        static let body = Font.system(size: 17, weight: .regular, design: .rounded)
        static let callout = Font.system(size: 16, weight: .regular, design: .rounded)
        static let subheadline = Font.system(size: 15, weight: .regular, design: .rounded)
        static let footnote = Font.system(size: 13, weight: .regular, design: .rounded)
        static let caption = Font.system(size: 12, weight: .regular, design: .rounded)
    }

    // MARK: - Spacing

    struct Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
        static let xxl: CGFloat = 48
    }

    // MARK: - Corner Radius

    struct CornerRadius {
        static let small: CGFloat = 8
        static let medium: CGFloat = 12
        static let large: CGFloat = 16
        static let xlarge: CGFloat = 24
    }

    // MARK: - Shadow

    struct Shadow {
        static let small = ShadowConfig(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
        static let medium = ShadowConfig(color: .black.opacity(0.15), radius: 8, x: 0, y: 4)
        static let large = ShadowConfig(color: .black.opacity(0.2), radius: 16, x: 0, y: 8)

        // Neon glows
        static let neonCyan = ShadowConfig(color: Colors.neonCyan.opacity(0.5), radius: 10, x: 0, y: 0)
        static let neonPurple = ShadowConfig(color: Colors.neonPurple.opacity(0.5), radius: 10, x: 0, y: 0)
        static let neonGreen = ShadowConfig(color: Colors.neonGreen.opacity(0.5), radius: 10, x: 0, y: 0)
    }

    struct ShadowConfig {
        let color: Color
        let radius: CGFloat
        let x: CGFloat
        let y: CGFloat
    }
}

// MARK: - View Modifiers

struct GlassmorphicCard: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.large)
                    .fill(NexusTheme.Colors.cardBackground.opacity(0.6))
                    .overlay(
                        RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.large)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: 10)
            )
            .background(
                RoundedRectangle(cornerRadius: NexusTheme.CornerRadius.large)
                    .fill(.ultraThinMaterial)
                    .opacity(0.3)
            )
    }
}

struct NeonGlow: ViewModifier {
    let color: Color
    let radius: CGFloat

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.5), radius: radius, x: 0, y: 0)
            .shadow(color: color.opacity(0.3), radius: radius * 2, x: 0, y: 0)
    }
}

struct PrimaryButton: ViewModifier {
    let gradient: LinearGradient

    func body(content: Content) -> some View {
        content
            .font(NexusTheme.Typography.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(gradient)
            .cornerRadius(NexusTheme.CornerRadius.large)
            .shadow(color: NexusTheme.Colors.neonCyan.opacity(0.3), radius: 10, x: 0, y: 5)
    }
}

// MARK: - View Extensions

extension View {
    func glassmorphicCard() -> some View {
        modifier(GlassmorphicCard())
    }

    func neonGlow(color: Color = NexusTheme.Colors.neonCyan, radius: CGFloat = 8) -> some View {
        modifier(NeonGlow(color: color, radius: radius))
    }

    func primaryButton(gradient: LinearGradient = NexusTheme.Colors.cyanPurpleGradient) -> some View {
        modifier(PrimaryButton(gradient: gradient))
    }
}

// Color extension for hex colors is defined in Extensions.swift
