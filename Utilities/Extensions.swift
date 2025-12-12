import SwiftUI
import Foundation

// MARK: - Color Extensions
extension Color {
    /// Initialize Color from hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - View Extensions
extension View {
    /// Apply glassmorphism effect
    func glassEffect(cornerRadius: CGFloat = 20) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(.ultraThinMaterial)
                    .background(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .fill(Color.white.opacity(0.05))
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.3),
                                Color.white.opacity(0.1),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
    }

    /// Apply sci-fi card style
    func sciFiCard() -> some View {
        self
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(hex: "1A1F35").opacity(0.9),
                                Color(hex: "0A0E1A").opacity(0.95)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color(hex: "00F5FF").opacity(0.3),
                                Color(hex: "8B5CF6").opacity(0.2),
                                Color.clear
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color(hex: "00F5FF").opacity(0.1), radius: 10, x: 0, y: 5)
    }

    /// Animate on appear
    func animateOnAppear(delay: Double = 0) -> some View {
        self
            .modifier(AnimateOnAppearModifier(delay: delay))
    }

    /// Shimmer loading effect
    func shimmer(isActive: Bool = true) -> some View {
        self.modifier(ShimmerModifier(isActive: isActive))
    }

    /// Pulse animation
    func pulseAnimation(duration: Double = 2.0) -> some View {
        self.modifier(PulseAnimationModifier(duration: duration))
    }
}

// MARK: - Animation Modifiers
struct AnimateOnAppearModifier: ViewModifier {
    let delay: Double
    @State private var isVisible = false

    func body(content: Content) -> some View {
        content
            .opacity(isVisible ? 1 : 0)
            .offset(y: isVisible ? 0 : 20)
            .animation(.easeOut(duration: 0.5).delay(delay), value: isVisible)
            .onAppear {
                isVisible = true
            }
    }
}

struct ShimmerModifier: ViewModifier {
    let isActive: Bool
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    if isActive {
                        LinearGradient(
                            colors: [
                                Color.clear,
                                Color.white.opacity(0.3),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geometry.size.width * 2)
                        .offset(x: phase * geometry.size.width * 2 - geometry.size.width)
                        .onAppear {
                            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                                phase = 1
                            }
                        }
                    }
                }
            )
            .clipped()
    }
}

struct PulseAnimationModifier: ViewModifier {
    let duration: Double
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.05 : 1.0)
            .opacity(isPulsing ? 0.8 : 1.0)
            .animation(
                .easeInOut(duration: duration)
                .repeatForever(autoreverses: true),
                value: isPulsing
            )
            .onAppear {
                isPulsing = true
            }
    }
}

// MARK: - Number Extensions
extension Double {
    /// Format as currency
    func asCurrency(code: String = "EUR") -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        formatter.maximumFractionDigits = 2
        formatter.minimumFractionDigits = 2
        return formatter.string(from: NSNumber(value: self)) ?? "\(code) \(self)"
    }

    /// Format as percentage
    func asPercentage(decimals: Int = 2) -> String {
        String(format: "%.\(decimals)f%%", self)
    }

    /// Format with abbreviation (K, M, B)
    func abbreviated() -> String {
        let num = abs(self)
        let sign = self < 0 ? "-" : ""

        switch num {
        case 1_000_000_000...:
            return "\(sign)\(String(format: "%.1f", num / 1_000_000_000))B"
        case 1_000_000...:
            return "\(sign)\(String(format: "%.1f", num / 1_000_000))M"
        case 1_000...:
            return "\(sign)\(String(format: "%.1f", num / 1_000))K"
        default:
            return "\(sign)\(String(format: "%.0f", num))"
        }
    }
}

extension Int {
    /// Format with thousands separator
    func formatted() -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        return formatter.string(from: NSNumber(value: self)) ?? "\(self)"
    }
}

// MARK: - Date Extensions
extension Date {
    /// Format as relative time (e.g., "2 hours ago")
    func relativeTime() -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: self, relativeTo: Date())
    }

    /// Format as short date string
    func shortFormat() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter.string(from: self)
    }

    /// Format as medium date string
    func mediumFormat() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }

    /// Format as time only
    func timeOnly() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .none
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
}

// MARK: - String Extensions
extension String {
    /// Mask card number showing only last 4 digits
    func maskCardNumber() -> String {
        guard self.count >= 4 else { return self }
        let lastFour = String(self.suffix(4))
        return "**** **** **** \(lastFour)"
    }

    /// Mask IBAN showing only last 4 characters
    func maskIBAN() -> String {
        guard self.count >= 4 else { return self }
        let lastFour = String(self.suffix(4))
        let prefix = String(self.prefix(4))
        return "\(prefix) **** **** \(lastFour)"
    }

    /// Format as IBAN with spaces
    func formatAsIBAN() -> String {
        var result = ""
        for (index, char) in self.enumerated() {
            if index > 0 && index % 4 == 0 {
                result += " "
            }
            result += String(char)
        }
        return result
    }
}

// MARK: - Gradient Presets
extension LinearGradient {
    static var neonCyan: LinearGradient {
        LinearGradient(
            colors: [Color(hex: "00F5FF"), Color(hex: "0EA5E9")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var neonPurple: LinearGradient {
        LinearGradient(
            colors: [Color(hex: "8B5CF6"), Color(hex: "6366F1")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var neonGreen: LinearGradient {
        LinearGradient(
            colors: [Color(hex: "10B981"), Color(hex: "059669")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var neonPink: LinearGradient {
        LinearGradient(
            colors: [Color(hex: "EC4899"), Color(hex: "DB2777")],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var darkBackground: LinearGradient {
        LinearGradient(
            colors: [Color(hex: "0A0E1A"), Color(hex: "1A1F35")],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    static var cardGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(hex: "1A1F35").opacity(0.9),
                Color(hex: "0A0E1A").opacity(0.95)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Haptic Feedback
enum HapticType {
    case light
    case medium
    case heavy
    case success
    case warning
    case error
    case selection
}

func triggerHaptic(_ type: HapticType) {
    switch type {
    case .light:
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    case .medium:
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    case .heavy:
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    case .success:
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    case .warning:
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    case .error:
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    case .selection:
        UISelectionFeedbackGenerator().selectionChanged()
    }
}
