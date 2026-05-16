import SwiftUI

// MARK: - Design System

enum Design {
    // Colors
    static let accent = Color(hex: "6C5CE7")
    static let accentSecondary = Color(hex: "00CEC9")
    static let destructive = Color(hex: "FF6B6B")
    static let success = Color(hex: "00B894")

    static let gradientPrimary = LinearGradient(
        colors: [Color(hex: "6C5CE7"), Color(hex: "A29BFE")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let gradientWarm = LinearGradient(
        colors: [Color(hex: "FD79A8"), Color(hex: "FDCB6E")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let gradientCool = LinearGradient(
        colors: [Color(hex: "00CEC9"), Color(hex: "6C5CE7")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
    static let gradientDanger = LinearGradient(
        colors: [Color(hex: "FF6B6B"), Color(hex: "FFA502")],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}

// MARK: - Glass Card Modifier

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 24
    var padding: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .shadow(color: .black.opacity(0.06), radius: 16, y: 8)
                    .overlay {
                        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.white.opacity(0.3), .white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 0.5
                            )
                    }
            }
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 24, padding: CGFloat = 0) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius, padding: padding))
    }
}

// MARK: - Animated Counter

struct AnimatedCounter: View {
    let value: Int
    let font: Font
    let color: Color

    var body: some View {
        Text("\(value)")
            .font(font)
            .foregroundStyle(color)
            .monospacedDigit()
            .contentTransition(.numericText(value: Double(value)))
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: value)
    }
}

// MARK: - Pulse Ring

struct PulseRing: View {
    let progress: Double
    let gradient: LinearGradient
    var lineWidth: CGFloat = 6
    var size: CGFloat = 120

    @State private var animate = false

    var body: some View {
        ZStack {
            // Track
            Circle()
                .stroke(.quaternary.opacity(0.5), lineWidth: lineWidth)

            // Progress
            Circle()
                .trim(from: 0, to: progress)
                .stroke(gradient, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.8, dampingFraction: 0.7), value: progress)

            // Glow at tip
            if progress > 0 {
                Circle()
                    .fill(gradient)
                    .frame(width: lineWidth * 2, height: lineWidth * 2)
                    .blur(radius: 4)
                    .offset(y: -size / 2)
                    .rotationEffect(.degrees(360 * progress - 90))
                    .animation(.spring(response: 0.8, dampingFraction: 0.7), value: progress)
            }
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Shimmer

struct Shimmer: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay {
                LinearGradient(
                    colors: [.clear, .white.opacity(0.1), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .offset(x: phase)
                .mask(content)
            }
            .onAppear {
                withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
                    phase = 200
                }
            }
    }
}
