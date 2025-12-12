import SwiftUI

/// Reusable account card component with glassmorphism design
struct AccountCardView: View {
    let accountType: String
    let accountNumber: String
    let balance: Double
    let currency: String
    let icon: String
    var isActive: Bool = true

    @State private var isPressed = false

    private var formattedBalance: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: NSNumber(value: balance)) ?? "0.00"
    }

    var body: some View {
        GlassCard(cornerRadius: 24, shadowRadius: isPressed ? 5 : 15) {
            VStack(spacing: 0) {
                // Header with icon and account type
                HStack {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(hex: "00F5FF").opacity(0.3),
                                        Color(hex: "7B2FF7").opacity(0.3)
                                    ],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 50, height: 50)

                        Image(systemName: icon)
                            .font(.system(size: 24))
                            .foregroundColor(Color(hex: "00F5FF"))
                    }

                    VStack(alignment: .leading, spacing: 4) {
                        Text(accountType)
                            .font(.headline)
                            .foregroundColor(.white)

                        Text(accountNumber)
                            .font(.caption)
                            .foregroundColor(.gray)
                            .tracking(2)
                    }

                    Spacer()

                    if isActive {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                            .overlay(
                                Circle()
                                    .stroke(Color.green.opacity(0.3), lineWidth: 4)
                            )
                    }
                }
                .padding(.bottom, 24)

                // Balance section
                VStack(alignment: .leading, spacing: 8) {
                    Text("Available Balance")
                        .font(.caption)
                        .foregroundColor(.gray)

                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(currency)
                            .font(.title3)
                            .foregroundColor(Color(hex: "00F5FF"))

                        Text(formattedBalance)
                            .font(.system(size: 36, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Spacer()

                // Quick actions
                HStack(spacing: 16) {
                    AccountQuickActionButton(icon: "arrow.up.circle.fill", label: "Send") {}
                    AccountQuickActionButton(icon: "arrow.down.circle.fill", label: "Receive") {}
                    AccountQuickActionButton(icon: "chart.bar.fill", label: "Analytics") {}
                }
                .padding(.top, 16)
            }
            .padding(20)
        }
        .frame(height: 240)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onTapGesture {
            withAnimation {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                }
            }
        }
    }
}

struct AccountQuickActionButton: View {
    let icon: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(Color(hex: "00F5FF"))

                Text(label)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.05))
            .cornerRadius(12)
        }
    }
}

#Preview {
    ZStack {
        Color.black
            .ignoresSafeArea()

        ScrollView {
            VStack(spacing: 20) {
                AccountCardView(
                    accountType: "Wealth Account",
                    accountNumber: "****5678",
                    balance: 125000.50,
                    currency: "$",
                    icon: "star.circle.fill"
                )

                AccountCardView(
                    accountType: "Savings Account",
                    accountNumber: "****1234",
                    balance: 45000.00,
                    currency: "$",
                    icon: "piggybank.fill"
                )
            }
            .padding()
        }
    }
}
