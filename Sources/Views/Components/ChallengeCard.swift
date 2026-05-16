import SwiftUI

struct ChallengeCard: View {
    let challenge: Challenge
    let isAnimating: Bool
    let onTap: () -> Void

    @State private var showDetail = false
    @State private var appeared = false

    private var gradient: LinearGradient {
        switch challenge.category {
        case .fitness: return Design.gradientPrimary
        case .quit: return Design.gradientDanger
        case .health: return Design.gradientWarm
        case .mindfulness: return Design.gradientCool
        default: return Design.gradientPrimary
        }
    }

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Emoji + mini progress ring
                ZStack {
                    PulseRing(
                        progress: challenge.progress,
                        gradient: gradient,
                        lineWidth: 3,
                        size: 56
                    )

                    Text(challenge.emoji)
                        .font(.system(size: 24))
                }
                .frame(width: 56, height: 56)

                // Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(challenge.name)
                        .font(.system(size: 17, weight: .semibold, design: .rounded))
                        .foregroundStyle(.primary)

                    HStack(spacing: 6) {
                        if challenge.isReversed {
                            Text("LESS IS MORE")
                                .font(.system(size: 9, weight: .heavy, design: .rounded))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 2)
                                .background(Design.destructive.opacity(0.8), in: Capsule())
                        } else {
                            Text("\(Int(challenge.progress * 100))%")
                                .font(.system(size: 11, weight: .bold, design: .rounded))
                                .foregroundStyle(.secondary)
                        }

                        Text("·")
                            .foregroundStyle(.quaternary)

                        Text("today \(challenge.todayCount)")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .foregroundStyle(.tertiary)
                    }
                }

                Spacer()

                // Counter
                VStack(spacing: 2) {
                    AnimatedCounter(
                        value: challenge.currentCount,
                        font: .system(size: 28, weight: .bold, design: .rounded),
                        color: .primary
                    )

                    if !challenge.isReversed {
                        Text("/ \(challenge.goalCount)")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(.quaternary)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 16)
            .glassCard()
            .scaleEffect(isAnimating ? 0.95 : 1.0)
            .opacity(appeared ? 1 : 0)
            .offset(y: appeared ? 0 : 20)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.impact(flexibility: .solid, intensity: 0.6), trigger: isAnimating)
        .contextMenu {
            Button { showDetail = true } label: {
                Label("Details", systemImage: "info.circle")
            }
            if !challenge.isCompleted {
                Button(role: .destructive) {
                    challenge.isActive = false
                } label: {
                    Label("Archive", systemImage: "archivebox")
                }
            }
        }
        .sheet(isPresented: $showDetail) {
            ChallengeDetailView(challenge: challenge)
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.8).delay(0.05)) {
                appeared = true
            }
        }
    }
}
