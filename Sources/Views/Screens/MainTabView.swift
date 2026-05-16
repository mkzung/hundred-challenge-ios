import SwiftUI

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Home", systemImage: "flame.fill", value: 0) {
                HomeView()
            }
            Tab("Explore", systemImage: "safari.fill", value: 1) {
                ExploreView()
            }
            Tab("Clubs", systemImage: "person.3.fill", value: 2) {
                ClubsView()
            }
            Tab("Profile", systemImage: "person.fill", value: 3) {
                ProfileView()
            }
        }
        .tint(Design.accent)
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [Challenge.self, ChallengeEntry.self, Club.self], inMemory: true)
}
