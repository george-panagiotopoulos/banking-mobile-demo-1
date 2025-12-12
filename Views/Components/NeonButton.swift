import SwiftUI

/// A futuristic neon-styled button for the NexusBank app
struct NeonButton: View {
    let title: String
    let icon: String?
    let style: NeonButtonStyle
    let isLoading: Bool
    let action: () -> Void

    init(
        _ title: String,
        icon: String? = nil,
        style: NeonButtonStyle = .primary,
        isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.style = style
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: {
            triggerHaptic(.medium)
            action()
        }) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: style.textColor))
                        .scaleEffect(0.8)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                            .font(.system(size: 16, weight: .semibold))
                    }

                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .foregroundColor(style.textColor)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                ZStack {
                    // Base gradient
                    RoundedRectangle(cornerRadius: 14)
                        .fill(style.gradient)

                    // Inner glow
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(style.glowColor.opacity(0.5), lineWidth: 1)
                        .blur(radius: 2)

                    // Border
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    style.glowColor.opacity(0.8),
                                    style.glowColor.opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                }
            )
            .shadow(color: style.glowColor.opacity(0.4), radius: 10, x: 0, y: 4)
            .shadow(color: style.glowColor.opacity(0.2), radius: 20, x: 0, y: 8)
        }
        .disabled(isLoading)
        .opacity(isLoading ? 0.7 : 1)
    }
}

enum NeonButtonStyle {
    case primary    // Cyan
    case secondary  // Purple
    case success    // Green
    case danger     // Pink/Red
    case ghost      // Transparent with border

    var gradient: LinearGradient {
        switch self {
        case .primary:
            return LinearGradient(
                colors: [Color(hex: "00F5FF").opacity(0.2), Color(hex: "0EA5E9").opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .secondary:
            return LinearGradient(
                colors: [Color(hex: "8B5CF6").opacity(0.2), Color(hex: "6366F1").opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .success:
            return LinearGradient(
                colors: [Color(hex: "10B981").opacity(0.2), Color(hex: "059669").opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .danger:
            return LinearGradient(
                colors: [Color(hex: "EC4899").opacity(0.2), Color(hex: "DB2777").opacity(0.1)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .ghost:
            return LinearGradient(
                colors: [Color.clear, Color.clear],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }

    var glowColor: Color {
        switch self {
        case .primary: return Color(hex: "00F5FF")
        case .secondary: return Color(hex: "8B5CF6")
        case .success: return Color(hex: "10B981")
        case .danger: return Color(hex: "EC4899")
        case .ghost: return Color(hex: "00F5FF")
        }
    }

    var textColor: Color {
        switch self {
        case .primary: return Color(hex: "00F5FF")
        case .secondary: return Color(hex: "8B5CF6")
        case .success: return Color(hex: "10B981")
        case .danger: return Color(hex: "EC4899")
        case .ghost: return Color(hex: "00F5FF")
        }
    }
}

/// Small icon button with neon effect
struct NeonIconButton: View {
    let icon: String
    let color: Color
    let size: CGFloat
    let action: () -> Void

    init(
        icon: String,
        color: Color = Color(hex: "00F5FF"),
        size: CGFloat = 44,
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.color = color
        self.size = size
        self.action = action
    }

    var body: some View {
        Button(action: {
            triggerHaptic(.light)
            action()
        }) {
            Image(systemName: icon)
                .font(.system(size: size * 0.4, weight: .semibold))
                .foregroundColor(color)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(color.opacity(0.15))
                )
                .overlay(
                    Circle()
                        .stroke(color.opacity(0.5), lineWidth: 1)
                )
                .shadow(color: color.opacity(0.3), radius: 8, x: 0, y: 2)
        }
    }
}

/// Floating action button with neon pulse
struct NeonFAB: View {
    let icon: String
    let color: Color
    let action: () -> Void

    @State private var isPulsing = false

    init(
        icon: String,
        color: Color = Color(hex: "00F5FF"),
        action: @escaping () -> Void
    ) {
        self.icon = icon
        self.color = color
        self.action = action
    }

    var body: some View {
        Button(action: {
            triggerHaptic(.medium)
            action()
        }) {
            ZStack {
                // Pulse ring
                Circle()
                    .stroke(color.opacity(0.3), lineWidth: 2)
                    .frame(width: 70, height: 70)
                    .scaleEffect(isPulsing ? 1.3 : 1.0)
                    .opacity(isPulsing ? 0 : 0.5)

                // Main button
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: color.opacity(0.5), radius: 15, x: 0, y: 5)

                Image(systemName: icon)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.white)
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: false)) {
                isPulsing = true
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ZStack {
        Color(hex: "0A0E1A").ignoresSafeArea()

        VStack(spacing: 20) {
            NeonButton("Continue", icon: "arrow.right", style: .primary) {}
            NeonButton("Authenticate", icon: "faceid", style: .secondary) {}
            NeonButton("Transfer", icon: "arrow.left.arrow.right", style: .success) {}
            NeonButton("Delete", icon: "trash", style: .danger) {}
            NeonButton("Cancel", style: .ghost) {}
            NeonButton("Loading...", style: .primary, isLoading: true) {}

            HStack(spacing: 20) {
                NeonIconButton(icon: "bell") {}
                NeonIconButton(icon: "gear", color: Color(hex: "8B5CF6")) {}
                NeonIconButton(icon: "qrcode", color: Color(hex: "10B981")) {}
            }
        }
        .padding()
    }
}
