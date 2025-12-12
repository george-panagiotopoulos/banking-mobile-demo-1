import SwiftUI

/// Circular progress indicator with neon glow
struct NeonProgressRing: View {
    let progress: Double // 0.0 to 1.0
    let size: CGFloat
    let lineWidth: CGFloat
    let color: Color
    let showPercentage: Bool

    init(
        progress: Double,
        size: CGFloat = 100,
        lineWidth: CGFloat = 8,
        color: Color = Color(hex: "00F5FF"),
        showPercentage: Bool = true
    ) {
        self.progress = min(max(progress, 0), 1)
        self.size = size
        self.lineWidth = lineWidth
        self.color = color
        self.showPercentage = showPercentage
    }

    var body: some View {
        ZStack {
            // Background ring
            Circle()
                .stroke(
                    color.opacity(0.2),
                    lineWidth: lineWidth
                )

            // Progress ring
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient(
                        colors: [color, color.opacity(0.6)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    style: StrokeStyle(
                        lineWidth: lineWidth,
                        lineCap: .round
                    )
                )
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(0.5), radius: 8)

            // Percentage text
            if showPercentage {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: size * 0.25, weight: .bold, design: .rounded))
                    .foregroundColor(color)
            }
        }
        .frame(width: size, height: size)
    }
}

/// Linear progress bar with neon glow
struct NeonProgressBar: View {
    let progress: Double
    let height: CGFloat
    let color: Color
    let showLabel: Bool
    let label: String?

    init(
        progress: Double,
        height: CGFloat = 8,
        color: Color = Color(hex: "00F5FF"),
        showLabel: Bool = false,
        label: String? = nil
    ) {
        self.progress = min(max(progress, 0), 1)
        self.height = height
        self.color = color
        self.showLabel = showLabel
        self.label = label
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if showLabel {
                HStack {
                    if let label = label {
                        Text(label)
                            .font(.caption)
                            .foregroundColor(.white.opacity(0.7))
                    }
                    Spacer()
                    Text("\(Int(progress * 100))%")
                        .font(.caption.bold())
                        .foregroundColor(color)
                }
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(color.opacity(0.2))

                    // Progress
                    RoundedRectangle(cornerRadius: height / 2)
                        .fill(
                            LinearGradient(
                                colors: [color.opacity(0.8), color],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress)
                        .shadow(color: color.opacity(0.5), radius: 4)
                }
            }
            .frame(height: height)
        }
    }
}

/// XP/Level progress bar for gamification
struct LevelProgressBar: View {
    let currentXP: Int
    let requiredXP: Int
    let level: Int

    private var progress: Double {
        Double(currentXP) / Double(requiredXP)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                // Level badge
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: "8B5CF6"), Color(hex: "6366F1")],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 50, height: 50)
                        .shadow(color: Color(hex: "8B5CF6").opacity(0.5), radius: 10)

                    Text("\(level)")
                        .font(.system(size: 20, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Level \(level)")
                        .font(.headline)
                        .foregroundColor(.white)

                    Text("\(currentXP.formatted()) / \(requiredXP.formatted()) XP")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.6))
                }

                Spacer()

                // Next level preview
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Next")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.5))

                    ZStack {
                        Circle()
                            .stroke(Color(hex: "8B5CF6").opacity(0.5), lineWidth: 2)
                            .frame(width: 36, height: 36)

                        Text("\(level + 1)")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Color(hex: "8B5CF6").opacity(0.7))
                    }
                }
            }

            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Background with glow
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color(hex: "8B5CF6").opacity(0.15))

                    // Animated progress
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(hex: "8B5CF6"),
                                    Color(hex: "00F5FF")
                                ],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress)
                        .shadow(color: Color(hex: "8B5CF6").opacity(0.6), radius: 8)
                        .overlay(
                            // Shimmer effect
                            RoundedRectangle(cornerRadius: 6)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color.white.opacity(0),
                                            Color.white.opacity(0.3),
                                            Color.white.opacity(0)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: 50)
                                .offset(x: -100)
                        )
                        .clipped()
                }
            }
            .frame(height: 12)
        }
        .padding()
        .sciFiCard()
    }
}

/// Streak counter with fire animation
struct StreakIndicator: View {
    let streakDays: Int
    let isActive: Bool

    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 12) {
            // Fire icon with animation
            ZStack {
                if isActive {
                    // Glow effect
                    Image(systemName: "flame.fill")
                        .font(.system(size: 32))
                        .foregroundColor(Color(hex: "F97316"))
                        .blur(radius: 8)
                        .opacity(isAnimating ? 0.8 : 0.4)
                }

                Image(systemName: "flame.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(
                        LinearGradient(
                            colors: isActive
                                ? [Color(hex: "FBBF24"), Color(hex: "F97316"), Color(hex: "EF4444")]
                                : [Color.gray.opacity(0.5), Color.gray.opacity(0.3)],
                            startPoint: .bottom,
                            endPoint: .top
                        )
                    )
                    .scaleEffect(isAnimating ? 1.1 : 1.0)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("\(streakDays) Day Streak")
                    .font(.headline)
                    .foregroundColor(.white)

                Text(isActive ? "Keep it going!" : "Start a new streak")
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.6))
            }

            Spacer()

            // Streak bonus indicator
            if streakDays >= 7 {
                VStack(spacing: 2) {
                    Text("+\(min(streakDays / 7, 5))x")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(Color(hex: "FBBF24"))

                    Text("Bonus")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.5))
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color(hex: "FBBF24").opacity(0.15))
                )
            }
        }
        .padding()
        .sciFiCard()
        .onAppear {
            if isActive {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    isAnimating = true
                }
            }
        }
    }
}

/// Points balance display with animated counter
struct PointsDisplay: View {
    let points: Int
    let pendingPoints: Int

    @State private var displayedPoints: Int = 0

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color(hex: "FBBF24"), Color(hex: "F59E0B")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color(hex: "FBBF24").opacity(0.5), radius: 10)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Nexus Points")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.7))

                    Text(displayedPoints.formatted())
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .contentTransition(.numericText())
                }

                Spacer()
            }

            if pendingPoints > 0 {
                HStack {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.caption)
                        .foregroundColor(Color(hex: "00F5FF"))

                    Text("+\(pendingPoints.formatted()) pending")
                        .font(.caption)
                        .foregroundColor(Color(hex: "00F5FF"))

                    Spacer()
                }
            }
        }
        .padding()
        .sciFiCard()
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                displayedPoints = points
            }
        }
    }
}

// MARK: - Preview
#Preview {
    ScrollView {
        VStack(spacing: 24) {
            HStack(spacing: 20) {
                NeonProgressRing(progress: 0.75)
                NeonProgressRing(progress: 0.45, color: Color(hex: "8B5CF6"))
                NeonProgressRing(progress: 0.90, color: Color(hex: "10B981"))
            }

            NeonProgressBar(progress: 0.65, showLabel: true, label: "Monthly Goal")

            LevelProgressBar(currentXP: 2450, requiredXP: 3000, level: 15)

            StreakIndicator(streakDays: 12, isActive: true)

            PointsDisplay(points: 24580, pendingPoints: 350)
        }
        .padding()
    }
    .background(Color(hex: "0A0E1A").ignoresSafeArea())
}
