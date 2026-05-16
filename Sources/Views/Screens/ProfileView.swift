import SwiftUI
import SwiftData

struct ProfileView: View {
    @Query private var challenges: [Challenge]
    @State private var authManager = AuthManager.shared
    @State private var healthKitService = HealthKitService.shared
    @State private var todaySteps = 0
    @State private var friends: [APIClient.Friend] = []
    @State private var showAddFriend = false
    @State private var friendUsername = ""
    @State private var showAuth = false
    @State private var appeared = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    // Avatar section
                    VStack(spacing: 14) {
                        ZStack {
                            Circle()
                                .fill(Design.accent.opacity(0.08))
                                .frame(width: 100, height: 100)
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 84, height: 84)
                                .overlay {
                                    Text(authManager.isLoggedIn
                                         ? (authManager.currentUser?.avatar_emoji ?? "🏆")
                                         : "🏆")
                                        .font(.system(size: 38))
                                }
                                .shadow(color: Design.accent.opacity(0.1), radius: 20, y: 8)
                        }
                        .scaleEffect(appeared ? 1 : 0.8)
                        .opacity(appeared ? 1 : 0)
                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.05), value: appeared)

                        if authManager.isLoggedIn {
                            Text(authManager.currentUser?.display_name ?? authManager.currentUser?.username ?? "")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                            Text("@\(authManager.currentUser?.username ?? "")")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                        } else {
                            Text("Guest")
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                            Text("Your data is saved locally")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.top, 16)

                    // Stats
                    HStack(spacing: 0) {
                        profileStat(value: "\(challenges.count)", label: "Active", icon: "flame.fill")
                        Divider().frame(height: 44)
                        profileStat(value: "\(totalCompleted)", label: "Done", icon: "checkmark.seal.fill")
                        Divider().frame(height: 44)
                        profileStat(value: "\(totalReps)", label: "Reps", icon: "bolt.fill")
                    }
                    .padding(.vertical, 16)
                    .glassCard()
                    .padding(.horizontal, 20)

                    // Sync banner for guests
                    if !authManager.isLoggedIn {
                        Button { showAuth = true } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Circle()
                                        .fill(Design.accent.opacity(0.12))
                                        .frame(width: 40, height: 40)
                                    Image(systemName: "arrow.triangle.2.circlepath")
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(Design.gradientPrimary)
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    Text("Enable Sync & Social")
                                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                                        .foregroundStyle(.primary)
                                    Text("Sync data, join clubs, compete with friends")
                                        .font(.system(size: 12, weight: .medium, design: .rounded))
                                        .foregroundStyle(.secondary)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundStyle(.quaternary)
                            }
                            .padding(16)
                            .glassCard(cornerRadius: 18)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 20)
                    }

                    // Friends
                    if authManager.isLoggedIn {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("FRIENDS")
                                    .font(.system(size: 11, weight: .heavy, design: .rounded))
                                    .foregroundStyle(.tertiary)
                                    .tracking(1)
                                Spacer()
                                Button { showAddFriend = true } label: {
                                    Image(systemName: "person.badge.plus")
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(Design.gradientPrimary)
                                }
                            }
                            .padding(.horizontal, 24)

                            if friends.isEmpty {
                                HStack {
                                    Image(systemName: "person.2")
                                        .foregroundStyle(.tertiary)
                                    Text("No friends yet")
                                        .font(.system(size: 14, weight: .medium, design: .rounded))
                                        .foregroundStyle(.secondary)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 20)
                                .glassCard()
                                .padding(.horizontal, 20)
                            } else {
                                VStack(spacing: 0) {
                                    ForEach(Array(friends.enumerated()), id: \.element.id) { idx, friend in
                                        HStack(spacing: 12) {
                                            Text(friend.avatar_emoji ?? "👤")
                                                .font(.system(size: 18))
                                            Text(friend.display_name ?? friend.username)
                                                .font(.system(size: 14, weight: .semibold, design: .rounded))
                                            Spacer()
                                        }
                                        .padding(.horizontal, 18)
                                        .padding(.vertical, 12)
                                        if idx < friends.count - 1 {
                                            Divider().padding(.horizontal, 18)
                                        }
                                    }
                                }
                                .glassCard()
                                .padding(.horizontal, 20)
                            }
                        }
                    }

                    // Health card
                    VStack(alignment: .leading, spacing: 10) {
                        Text("APPLE HEALTH")
                            .font(.system(size: 11, weight: .heavy, design: .rounded))
                            .foregroundStyle(.tertiary)
                            .tracking(1)
                            .padding(.horizontal, 24)

                        HStack(spacing: 14) {
                            ZStack {
                                Circle()
                                    .fill(Color.red.opacity(0.12))
                                    .frame(width: 44, height: 44)
                                Image(systemName: "heart.fill")
                                    .foregroundStyle(.red)
                                    .font(.system(size: 18))
                            }

                            VStack(alignment: .leading, spacing: 2) {
                                Text("Steps Today")
                                    .font(.system(size: 12, weight: .medium, design: .rounded))
                                    .foregroundStyle(.secondary)
                                AnimatedCounter(
                                    value: todaySteps,
                                    font: .system(size: 22, weight: .bold, design: .rounded),
                                    color: .primary
                                )
                            }

                            Spacer()

                            Button {
                                Task {
                                    await healthKitService.requestAuthorization()
                                    todaySteps = await healthKitService.getTodaySteps()
                                }
                            } label: {
                                Text("Sync")
                                    .font(.system(size: 13, weight: .bold, design: .rounded))
                                    .foregroundStyle(Design.gradientPrimary)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Design.accent.opacity(0.1), in: Capsule())
                            }
                        }
                        .padding(16)
                        .glassCard(cornerRadius: 18)
                        .padding(.horizontal, 20)
                    }

                    // Sign out
                    if authManager.isLoggedIn {
                        Button(role: .destructive) {
                            Task { await authManager.logout() }
                        } label: {
                            Text("Sign Out")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                                .foregroundStyle(Design.destructive)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .glassCard(cornerRadius: 14)
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 4)
                    }
                }
                .padding(.bottom, 40)
            }
            .navigationTitle("Profile")
            .sheet(isPresented: $showAuth) { AuthView() }
            .alert("Add Friend", isPresented: $showAddFriend) {
                TextField("Username", text: $friendUsername)
                Button("Add") {
                    Task {
                        try? await APIClient.shared.sendFriendRequest(username: friendUsername)
                        friendUsername = ""
                        friends = (try? await APIClient.shared.getFriends()) ?? []
                    }
                }
                Button("Cancel", role: .cancel) { friendUsername = "" }
            }
            .task {
                todaySteps = await healthKitService.getTodaySteps()
                if authManager.isLoggedIn {
                    friends = (try? await APIClient.shared.getFriends()) ?? []
                }
            }
            .onAppear {
                withAnimation { appeared = true }
            }
        }
    }

    private var totalCompleted: Int { challenges.filter(\.isCompleted).count }
    private var totalReps: Int { challenges.reduce(0) { $0 + $1.currentCount } }

    private func profileStat(value: String, label: String, icon: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 13))
                .foregroundStyle(Design.gradientPrimary)
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text(label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.tertiary)
                .textCase(.uppercase)
                .tracking(0.5)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ProfileView()
        .modelContainer(for: [Challenge.self, ChallengeEntry.self], inMemory: true)
}
