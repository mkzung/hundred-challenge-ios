import SwiftUI

struct ExploreView: View {
    @State private var leaderboard: [APIClient.LeaderboardEntry] = []
    @State private var authManager = AuthManager.shared
    @State private var clubs: [APIClient.ServerClub] = []
    @State private var appeared = false

    private let presetChallenges: [(String, String, String, Color)] = [
        ("100 Push-Ups", "💪", "Complete 100 push-ups", Color(hex: "6C5CE7")),
        ("Morning Run", "🏃", "Run every morning", Color(hex: "00CEC9")),
        ("Quit Smoking", "🚭", "Less is better", Color(hex: "FF6B6B")),
        ("Meditation", "🧘", "30 day streak", Color(hex: "FDCB6E")),
        ("Hydration", "💧", "8 glasses daily", Color(hex: "74B9FF")),
        ("Cold Shower", "🧊", "30 days of cold", Color(hex: "A29BFE")),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 28) {
                    // Featured challenges
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("POPULAR CHALLENGES")

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(Array(presetChallenges.enumerated()), id: \.element.0) { idx, item in
                                    featuredCard(name: item.0, emoji: item.1, desc: item.2, color: item.3, index: idx)
                                }
                            }
                            .padding(.horizontal, 20)
                        }
                    }

                    // Categories
                    VStack(alignment: .leading, spacing: 14) {
                        sectionHeader("CATEGORIES")

                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                            ForEach(ChallengeCategory.allCases, id: \.self) { cat in
                                categoryCard(cat)
                            }
                        }
                        .padding(.horizontal, 20)
                    }

                    // Leaderboard
                    if !leaderboard.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            sectionHeader("LEADERBOARD")

                            VStack(spacing: 0) {
                                ForEach(Array(leaderboard.enumerated()), id: \.element.id) { idx, entry in
                                    leaderboardRow(rank: idx + 1, entry: entry)
                                    if idx < leaderboard.count - 1 {
                                        Divider().padding(.horizontal, 20)
                                    }
                                }
                            }
                            .glassCard()
                            .padding(.horizontal, 20)
                        }
                    }

                    // Sign up prompt for guests
                    if !authManager.isLoggedIn {
                        VStack(spacing: 14) {
                            Text("🏆")
                                .font(.system(size: 36))
                            Text("Sign up to compete")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                            Text("Create an account to see leaderboards and join clubs")
                                .font(.system(size: 13, design: .rounded))
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                        .glassCard()
                        .padding(.horizontal, 20)
                    }
                }
                .padding(.vertical, 8)
                .padding(.bottom, 40)
            }
            .refreshable { await loadData() }
            .navigationTitle("Explore")
            .task { await loadData() }
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .heavy, design: .rounded))
            .foregroundStyle(.tertiary)
            .tracking(1)
            .padding(.horizontal, 24)
    }

    private func loadData() async {
        guard authManager.isLoggedIn else { return }
        leaderboard = (try? await APIClient.shared.getLeaderboard()) ?? []
        clubs = (try? await APIClient.shared.getClubs()) ?? []
    }

    private func featuredCard(name: String, emoji: String, desc: String, color: Color, index: Int) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            ZStack {
                Circle()
                    .fill(color.opacity(0.15))
                    .frame(width: 44, height: 44)
                Text(emoji)
                    .font(.system(size: 22))
            }

            Text(name)
                .font(.system(size: 14, weight: .bold, design: .rounded))
                .lineLimit(1)

            Text(desc)
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .frame(width: 140, alignment: .leading)
        .padding(16)
        .glassCard(cornerRadius: 18)
        .opacity(appeared ? 1 : 0)
        .offset(y: appeared ? 0 : 15)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.05)) {
                appeared = true
            }
        }
    }

    private func categoryCard(_ category: ChallengeCategory) -> some View {
        HStack(spacing: 10) {
            Image(systemName: category.icon)
                .font(.system(size: 16))
                .foregroundStyle(Design.gradientPrimary)
                .frame(width: 28)
            Text(category.rawValue)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.quaternary)
        }
        .padding(14)
        .glassCard(cornerRadius: 14)
    }

    private func leaderboardRow(rank: Int, entry: APIClient.LeaderboardEntry) -> some View {
        HStack(spacing: 12) {
            // Rank badge
            ZStack {
                if rank <= 3 {
                    Circle()
                        .fill(rank == 1 ? Color(hex: "FFD700").opacity(0.2) :
                              rank == 2 ? Color(hex: "C0C0C0").opacity(0.2) :
                              Color(hex: "CD7F32").opacity(0.2))
                        .frame(width: 28, height: 28)
                }
                Text("\(rank)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(rank <= 3 ? .primary : .secondary)
            }
            .frame(width: 28)

            Text(entry.avatar_emoji ?? "👤")
                .font(.system(size: 18))

            VStack(alignment: .leading, spacing: 2) {
                Text(entry.display_name ?? entry.username)
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Text("\(entry.total_reps ?? 0) reps")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            if rank <= 3 {
                Text(rank == 1 ? "🥇" : rank == 2 ? "🥈" : "🥉")
                    .font(.system(size: 16))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
    }
}

#Preview { ExploreView() }
