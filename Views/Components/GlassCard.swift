import SwiftUI

/// Glassmorphism card component with sci-fi styling
struct GlassCard<Content: View>: View {
    let content: Content
    var cornerRadius: CGFloat = 20
    var borderWidth: CGFloat = 1
    var shadowRadius: CGFloat = 10
    var blur: CGFloat = 10

    init(
        cornerRadius: CGFloat = 20,
        borderWidth: CGFloat = 1,
        shadowRadius: CGFloat = 10,
        blur: CGFloat = 10,
        @ViewBuilder content: () -> Content
    ) {
        self.cornerRadius = cornerRadius
        self.borderWidth = borderWidth
        self.shadowRadius = shadowRadius
        self.blur = blur
        self.content = content()
    }

    var body: some View {
        ZStack {
            // Background blur effect
            RoundedRectangle(cornerRadius: cornerRadius)
                .fill(.ultraThinMaterial)
                .background(
                    LinearGradient(
                        colors: [
                            Color(hex: "00F5FF").opacity(0.1),
                            Color(hex: "7B2FF7").opacity(0.05)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.3),
                                    Color(hex: "00F5FF").opacity(0.3)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: borderWidth
                        )
                )
                .shadow(color: Color(hex: "00F5FF").opacity(0.3), radius: shadowRadius, x: 0, y: 5)

            content
                .padding()
        }
        .cornerRadius(cornerRadius)
    }
}

// Color extension for hex colors is defined in Extensions.swift

#Preview {
    ZStack {
        Color.black
            .ignoresSafeArea()

        VStack(spacing: 20) {
            GlassCard {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Glass Card")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.white)

                    Text("Premium glassmorphism effect")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
    }
}
