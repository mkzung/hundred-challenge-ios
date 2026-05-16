import SwiftUI
import SwiftData

struct ClubsView: View {
    @State private var clubs: [APIClient.ServerClub] = []
    @State private var showCreateClub = false
    @State private var isLoading = false
    @State private var authManager = AuthManager.shared
    @State private var showAuth = false

    var body: some View {
        NavigationStack {
            ScrollView {
                if !authManager.isLoggedIn {
                    // Guest prompt
                    VStack(spacing: 20) {
                        Spacer().frame(height: 60)
                        ZStack {
                            Circle()
                                .fill(Design.accent.opacity(0.06))
                                .frame(width: 140, height: 140)
                            Text("👥")
                                .font(.system(size: 52))
                        }
                        Text("Join the Community")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                        Text("Create an account to join clubs,\ncompete with friends")
                            .font(.system(size: 15, design: .rounded))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button { showAuth = true } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "person.badge.plus")
                                    .font(.system(size: 14, weight: .bold))
                                Text("Sign Up")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 14)
                            .background(Design.gradientPrimary, in: Capsule())
                            .shadow(color: Design.accent.opacity(0.3), radius: 12, y: 6)
                        }
                    }
                    .frame(maxWidth: .infinity)
                } else if clubs.isEmpty && !isLoading {
                    VStack(spacing: 20) {
                        Spacer().frame(height: 60)
                        ZStack {
                            Circle()
                                .fill(Design.accent.opacity(0.06))
                                .frame(width: 140, height: 140)
                            Text("🏠")
                                .font(.system(size: 52))
                        }
                        Text("No Clubs Yet")
                            .font(.system(size: 22, weight: .bold, design: .rounded))
                        Text("Create or join a club to\ncompete together")
                            .font(.system(size: 15, design: .rounded))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        Button { showCreateClub = true } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "plus")
                                    .font(.system(size: 14, weight: .bold))
                                Text("Create Club")
                                    .font(.system(size: 16, weight: .semibold, design: .rounded))
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 28)
                            .padding(.vertical, 14)
                            .background(Design.gradientPrimary, in: Capsule())
                            .shadow(color: Design.accent.opacity(0.3), radius: 12, y: 6)
                        }
                    }
                    .frame(maxWidth: .infinity)
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(clubs, id: \.id) { club in
                            clubRow(club)
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
            .refreshable { await loadClubs() }
            .navigationTitle("Clubs")
            .toolbar {
                if authManager.isLoggedIn {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button { showCreateClub = true } label: {
                            Image(systemName: "plus")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 32, height: 32)
                                .background(Design.gradientPrimary, in: Circle())
                        }
                    }
                }
            }
            .sheet(isPresented: $showCreateClub) {
                CreateClubView(onCreated: { await loadClubs() })
            }
            .sheet(isPresented: $showAuth) {
                AuthView()
            }
            .task { await loadClubs() }
        }
    }

    private func loadClubs() async {
        guard authManager.isLoggedIn else { return }
        isLoading = true
        clubs = (try? await APIClient.shared.getClubs()) ?? []
        isLoading = false
    }

    private func clubRow(_ club: APIClient.ServerClub) -> some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(Design.accent.opacity(0.1))
                    .frame(width: 48, height: 48)
                Text(club.emoji ?? "👥")
                    .font(.system(size: 22))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(club.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Text(club.challenge_name)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 4) {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 10))
                Text("\(club.member_count ?? 0)")
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            .foregroundStyle(.secondary)

            Button {
                Task { try? await APIClient.shared.joinClub(id: club.id); await loadClubs() }
            } label: {
                Text("Join")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 7)
                    .background(Design.gradientPrimary, in: Capsule())
            }
        }
        .padding(16)
        .glassCard(cornerRadius: 18)
    }
}

struct CreateClubView: View {
    @Environment(\.dismiss) private var dismiss
    var onCreated: () async -> Void

    @State private var name = ""
    @State private var emoji = "👥"
    @State private var challengeName = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Emoji display
                Text(emoji)
                    .font(.system(size: 56))
                    .frame(width: 88, height: 88)
                    .background(.ultraThinMaterial, in: Circle())
                    .padding(.top, 24)

                VStack(spacing: 14) {
                    VStack(spacing: 12) {
                        HStack {
                            Text("Name")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                            Spacer()
                            TextField("Club name", text: $name)
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .multilineTextAlignment(.trailing)
                        }
                        Divider()
                        HStack {
                            Text("Emoji")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                            Spacer()
                            TextField("👥", text: $emoji)
                                .font(.system(size: 15))
                                .multilineTextAlignment(.trailing)
                                .frame(width: 40)
                        }
                        Divider()
                        HStack {
                            Text("Challenge")
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(.secondary)
                            Spacer()
                            TextField("e.g. 100 Push-ups", text: $challengeName)
                                .font(.system(size: 15, weight: .medium, design: .rounded))
                                .multilineTextAlignment(.trailing)
                        }
                    }
                    .padding(18)
                    .glassCard(cornerRadius: 18)
                }
                .padding(.horizontal, 20)

                Spacer()
            }
            .navigationTitle("Create Club")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .font(.system(size: 15, design: .rounded))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        Task {
                            _ = try? await APIClient.shared.createClub(name: name, emoji: emoji, challengeName: challengeName)
                            await onCreated()
                            dismiss()
                        }
                    } label: {
                        Text("Create")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Design.gradientPrimary, in: Capsule())
                    }
                    .disabled(name.isEmpty || challengeName.isEmpty)
                }
            }
        }
    }
}

#Preview { ClubsView() }
