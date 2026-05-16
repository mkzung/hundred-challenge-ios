import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(filter: #Predicate<Challenge> { $0.isActive }, sort: \Challenge.createdAt, order: .reverse)
    private var challenges: [Challenge]

    @Environment(\.modelContext) private var modelContext
    @State private var showNewChallenge = false
    @State private var animatingChallengeID: UUID?
    @State private var isSyncing = false
    @State private var authManager = AuthManager.shared
    @State private var headerAppeared = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                backgroundGradient

                ScrollView {
                    VStack(spacing: 0) {
                        // Hero stats
                        heroSection
                            .padding(.bottom, 24)

                        if challenges.isEmpty && !isSyncing {
                            emptyState
                        } else {
                            LazyVStack(spacing: 14) {
                                ForEach(Array(challenges.enumerated()), id: \.element.id) { index, challenge in
                                    ChallengeCard(
                                        challenge: challenge,
                                        isAnimating: animatingChallengeID == challenge.id,
                                        onTap: { incrementChallenge(challenge) }
                                    )
                                }
                            }
                            .padding(.horizontal, 20)
                        }

                        Spacer(minLength: 100)
                    }
                }
                .refreshable { if authManager.isLoggedIn { await syncFromServer() } }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Text("100")
                        .font(.system(size: 24, weight: .black, design: .rounded))
                        .foregroundStyle(Design.gradientPrimary)
                    + Text("Challenge")
                        .font(.system(size: 24, weight: .light, design: .rounded))
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showNewChallenge = true } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(Design.gradientPrimary, in: Circle())
                    }
                }
            }
            .sheet(isPresented: $showNewChallenge) {
                NewChallengeView()
            }
            .task { if authManager.isLoggedIn { await syncFromServer() } }
        }
    }

    // MARK: - Hero Section

    private var heroSection: some View {
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                statPill(value: "\(challenges.count)", label: "Active", icon: "flame.fill", gradient: Design.gradientWarm)
                statPill(value: "\(totalToday)", label: "Today", icon: "bolt.fill", gradient: Design.gradientPrimary)
                statPill(value: "\(completedCount)", label: "Done", icon: "checkmark.seal.fill", gradient: Design.gradientCool)
            }
            .padding(.horizontal, 20)
            .padding(.top, 8)
        }
        .opacity(headerAppeared ? 1 : 0)
        .offset(y: headerAppeared ? 0 : -10)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.8).delay(0.1)) {
                headerAppeared = true
            }
        }
    }

    private func statPill(value: String, label: String, icon: String, gradient: LinearGradient) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundStyle(gradient)

            Text(value)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .monospacedDigit()

            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
                .textCase(.uppercase)
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassCard(cornerRadius: 18)
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        ZStack {
            Color(.systemBackground)
            LinearGradient(
                colors: [
                    Design.accent.opacity(0.03),
                    Color.clear,
                    Design.accentSecondary.opacity(0.02),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
        .ignoresSafeArea()
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 24) {
            Spacer().frame(height: 60)

            ZStack {
                Circle()
                    .fill(Design.accent.opacity(0.08))
                    .frame(width: 120, height: 120)

                Circle()
                    .fill(Design.accent.opacity(0.04))
                    .frame(width: 160, height: 160)

                Text("🎯")
                    .font(.system(size: 48))
            }

            VStack(spacing: 8) {
                Text("Start Your Journey")
                    .font(.system(size: 24, weight: .bold, design: .rounded))

                Text("Create a challenge and tap to count.\nEvery rep matters.")
                    .font(.system(size: 15, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }

            Button { showNewChallenge = true } label: {
                HStack(spacing: 8) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .bold))
                    Text("New Challenge")
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 28)
                .padding(.vertical, 14)
                .background(Design.gradientPrimary, in: Capsule())
                .shadow(color: Design.accent.opacity(0.3), radius: 12, y: 6)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Computed

    private var totalToday: Int {
        challenges.reduce(0) { $0 + $1.todayCount }
    }

    private var completedCount: Int {
        challenges.filter(\.isCompleted).count
    }

    // MARK: - Actions

    private func incrementChallenge(_ challenge: Challenge) {
        let entry = ChallengeEntry()
        entry.challenge = challenge
        challenge.entries.append(entry)
        challenge.currentCount += 1
        modelContext.insert(entry)

        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            animatingChallengeID = challenge.id
        }

        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()

        if authManager.isLoggedIn, let serverId = challenge.serverId {
            Task { _ = try? await APIClient.shared.incrementChallenge(id: serverId) }
        }

        if challenge.category == .fitness {
            Task { await HealthKitService.shared.logWorkout(name: challenge.name) }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            animatingChallengeID = nil
        }
    }

    private func syncFromServer() async {
        isSyncing = true
        defer { isSyncing = false }
        do {
            let serverChallenges = try await APIClient.shared.getChallenges()
            for sc in serverChallenges {
                let scId = sc.id
                let descriptor = FetchDescriptor<Challenge>(predicate: #Predicate { $0.serverId == scId })
                let existing = try? modelContext.fetch(descriptor)
                if let local = existing?.first {
                    local.currentCount = sc.current_count ?? local.currentCount
                } else {
                    let challenge = Challenge(
                        name: sc.name,
                        emoji: sc.emoji ?? "🎯",
                        goalCount: sc.goal_count ?? 100,
                        isReversed: (sc.is_reversed ?? 0) == 1,
                        category: ChallengeCategory(rawValue: sc.category ?? "fitness") ?? .fitness
                    )
                    challenge.currentCount = sc.current_count ?? 0
                    challenge.serverId = sc.id
                    modelContext.insert(challenge)
                }
            }
            try? modelContext.save()
        } catch {
            print("Sync failed: \(error)")
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(for: [Challenge.self, ChallengeEntry.self, Club.self], inMemory: true)
}
