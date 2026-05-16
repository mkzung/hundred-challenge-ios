import SwiftUI
import SwiftData

@main
struct HundredChallengeApp: App {
    let container: ModelContainer
    @State private var authManager = AuthManager.shared

    init() {
        let schema = Schema([
            Challenge.self,
            ChallengeEntry.self,
            Club.self,
        ])
        let config = ModelConfiguration(schema: schema)
        do {
            container = try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
        .modelContainer(container)
    }
}
