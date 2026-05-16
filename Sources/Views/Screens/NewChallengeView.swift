import SwiftUI
import SwiftData

struct NewChallengeView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var authManager = AuthManager.shared

    @State private var name = ""
    @State private var emoji = "🎯"
    @State private var goalCount = 100
    @State private var category: ChallengeCategory = .fitness
    @State private var isReversed = false
    @State private var syncHealthKit = true
    @State private var selectedPreset: String?

    private let presets: [(String, String, Int, ChallengeCategory, Bool)] = [
        ("Push-ups", "💪", 100, .fitness, false),
        ("Squats", "🦵", 100, .fitness, false),
        ("Running km", "🏃", 50, .fitness, false),
        ("Meditation", "🧘", 30, .mindfulness, false),
        ("Reading", "📖", 100, .productivity, false),
        ("Water", "💧", 8, .health, false),
        ("Quit Smoking", "🚭", 0, .quit, true),
        ("Cold Shower", "🧊", 30, .health, false),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 28) {
                    emojiHeader
                    presetsSection
                    customizeSection
                    categorySection
                }
                .padding(.bottom, 100)
            }
            .navigationTitle("New Challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .font(.system(size: 15, design: .rounded))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { createChallenge() } label: {
                        Text("Create")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 6)
                            .background(Design.gradientPrimary, in: Capsule())
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }

    // MARK: - Sections

    private var emojiHeader: some View {
        VStack(spacing: 12) {
            Text(emoji)
                .font(.system(size: 56))
                .frame(width: 88, height: 88)
                .background(.ultraThinMaterial, in: Circle())
                .shadow(color: Design.accent.opacity(0.1), radius: 20, y: 8)

            if !name.isEmpty {
                Text(name)
                    .font(.system(size: 20, weight: .semibold, design: .rounded))
            }
        }
        .padding(.top, 16)
        .animation(.spring(response: 0.4), value: name)
    }

    private var presetsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("QUICK START")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(.tertiary)
                .tracking(1)
                .padding(.horizontal, 4)

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 10) {
                ForEach(presets, id: \.0) { preset in
                    presetButton(preset)
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func presetButton(_ preset: (String, String, Int, ChallengeCategory, Bool)) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) {
                name = preset.0
                emoji = preset.1
                goalCount = preset.2
                category = preset.3
                isReversed = preset.4
                selectedPreset = preset.0
            }
        } label: {
            VStack(spacing: 6) {
                Text(preset.1).font(.system(size: 24))
                Text(preset.0)
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(selectedPreset == preset.0 ? Design.accent.opacity(0.12) : Color.clear)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(selectedPreset == preset.0 ? Design.accent.opacity(0.4) : Color.secondary.opacity(0.15), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var customizeSection: some View {
        VStack(spacing: 14) {
            Text("CUSTOMIZE")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(.tertiary)
                .tracking(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 12) {
                formRow(label: "Name") {
                    TextField("Challenge name", text: $name)
                        .font(.system(size: 15, weight: .medium, design: .rounded))
                        .multilineTextAlignment(.trailing)
                }
                Divider()
                formRow(label: "Emoji") {
                    TextField("🎯", text: $emoji)
                        .font(.system(size: 15))
                        .multilineTextAlignment(.trailing)
                        .frame(width: 40)
                }
                Divider()
                goalRow
                Divider()
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Less is better")
                            .font(.system(size: 14, weight: .medium, design: .rounded))
                        Text("Track habits you want to reduce")
                            .font(.system(size: 11, design: .rounded))
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                    Toggle("", isOn: $isReversed).tint(Design.accent)
                }
            }
            .padding(18)
            .glassCard(cornerRadius: 18)
        }
        .padding(.horizontal, 20)
    }

    private func formRow<Content: View>(label: String, @ViewBuilder content: () -> Content) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
            Spacer()
            content()
        }
    }

    private var goalRow: some View {
        HStack {
            Text("Goal")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.secondary)
            Spacer()
            HStack(spacing: 12) {
                Button {
                    if goalCount > 1 { goalCount -= (goalCount > 20 ? 10 : 1) }
                } label: {
                    Image(systemName: "minus")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: 28, height: 28)
                        .background(.quaternary, in: Circle())
                }
                Text("\(goalCount)")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .frame(width: 50)
                    .contentTransition(.numericText(value: Double(goalCount)))
                    .animation(.snappy, value: goalCount)
                Button {
                    goalCount += (goalCount >= 20 ? 10 : 1)
                } label: {
                    Image(systemName: "plus")
                        .font(.system(size: 12, weight: .bold))
                        .frame(width: 28, height: 28)
                        .background(.quaternary, in: Circle())
                }
            }
            .buttonStyle(.plain)
        }
    }

    private var categorySection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("CATEGORY")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .foregroundStyle(.tertiary)
                .tracking(1)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(ChallengeCategory.allCases, id: \.self) { cat in
                        categoryChip(cat)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
    }

    private func categoryChip(_ cat: ChallengeCategory) -> some View {
        Button {
            withAnimation(.spring(response: 0.3)) { category = cat }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: cat.icon).font(.system(size: 12))
                Text(cat.rawValue).font(.system(size: 12, weight: .semibold, design: .rounded))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(
                category == cat ? Design.accent.opacity(0.15) : Color.clear,
                in: Capsule()
            )
            .overlay(
                Capsule().strokeBorder(
                    category == cat ? Design.accent.opacity(0.4) : Color.secondary.opacity(0.15),
                    lineWidth: 1
                )
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Action

    private func createChallenge() {
        let challenge = Challenge(
            name: name, emoji: emoji, goalCount: goalCount,
            isReversed: isReversed, category: category,
            healthKitActivityType: syncHealthKit ? "functionalStrengthTraining" : nil
        )
        modelContext.insert(challenge)
        dismiss()

        if authManager.isLoggedIn {
            Task {
                do {
                    let sc = try await APIClient.shared.createChallenge(
                        name: name, emoji: emoji, goalCount: goalCount,
                        isReversed: isReversed, category: category.rawValue
                    )
                    challenge.serverId = sc.id
                } catch {
                    print("Failed to create on server: \(error)")
                }
            }
        }

        if syncHealthKit {
            Task { await HealthKitService.shared.requestAuthorization() }
        }
    }
}

#Preview {
    NewChallengeView()
        .modelContainer(for: [Challenge.self, ChallengeEntry.self], inMemory: true)
}
