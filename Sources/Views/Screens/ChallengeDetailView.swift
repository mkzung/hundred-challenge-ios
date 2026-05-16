import SwiftUI

struct ChallengeDetailView: View {
    let challenge: Challenge
    @Environment(\.dismiss) private var dismiss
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
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    // Hero
                    VStack(spacing: 16) {
                        Text(challenge.emoji)
                            .font(.system(size: 56))
                            .scaleEffect(appeared ? 1 : 0.5)
                            .animation(.spring(response: 0.5, dampingFraction: 0.6).delay(0.1), value: appeared)

                        AnimatedCounter(
                            value: challenge.currentCount,
                            font: .system(size: 64, weight: .black, design: .rounded),
                            color: .primary
                        )

                        Text("of \(challenge.goalCount)")
                            .font(.system(size: 18, weight: .medium, design: .rounded))
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, 24)

                    // Progress ring
                    PulseRing(progress: challenge.progress, gradient: gradient, lineWidth: 8, size: 140)
                        .overlay {
                            Text("\(Int(challenge.progress * 100))%")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundStyle(gradient)
                        }
                        .scaleEffect(appeared ? 1 : 0.8)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.2), value: appeared)

                    // Stats row
                    HStack(spacing: 0) {
                        detailStat(title: "Today", value: "\(challenge.todayCount)", icon: "bolt.fill")
                        Divider().frame(height: 40)
                        detailStat(title: "Streak", value: "\(calculateStreak())", icon: "flame.fill")
                        Divider().frame(height: 40)
                        detailStat(title: "Days", value: "\(daysSinceStart())", icon: "calendar")
                    }
                    .padding(.vertical, 16)
                    .glassCard(cornerRadius: 20)
                    .padding(.horizontal, 20)

                    // Activity
                    if !challenge.entries.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("RECENT ACTIVITY")
                                .font(.system(size: 11, weight: .heavy, design: .rounded))
                                .foregroundStyle(.tertiary)
                                .tracking(1)
                                .padding(.horizontal, 24)

                            VStack(spacing: 0) {
                                ForEach(Array(challenge.entries.suffix(8).reversed().enumerated()), id: \.element.id) { idx, entry in
                                    HStack(spacing: 12) {
                                        Circle()
                                            .fill(gradient)
                                            .frame(width: 6, height: 6)

                                        Text(entry.timestamp, style: .relative)
                                            .font(.system(size: 14, weight: .medium, design: .rounded))
                                            .foregroundStyle(.secondary)

                                        Spacer()

                                        Text("+1")
                                            .font(.system(size: 12, weight: .bold, design: .rounded))
                                            .foregroundStyle(.tertiary)
                                    }
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)

                                    if idx < min(7, challenge.entries.count - 1) {
                                        Divider().padding(.leading, 38)
                                    }
                                }
                            }
                            .glassCard(cornerRadius: 16)
                            .padding(.horizontal, 20)
                        }
                    }
                }
                .padding(.bottom, 40)
            }
            .navigationTitle(challenge.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                }
            }
            .onAppear {
                withAnimation { appeared = true }
            }
        }
    }

    private func detailStat(title: String, value: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundStyle(.tertiary)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text(title)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
                .textCase(.uppercase)
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
    }

    private func calculateStreak() -> Int {
        let calendar = Calendar.current
        var streak = 0
        var date = Date()
        let grouped = Dictionary(grouping: challenge.entries) { entry in
            calendar.startOfDay(for: entry.timestamp)
        }
        while grouped[calendar.startOfDay(for: date)] != nil {
            streak += 1
            date = calendar.date(byAdding: .day, value: -1, to: date)!
        }
        return streak
    }

    private func daysSinceStart() -> Int {
        Calendar.current.dateComponents([.day], from: challenge.createdAt, to: Date()).day ?? 0
    }
}
