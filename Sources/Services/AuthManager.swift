import SwiftUI
import Observation

@Observable
@MainActor
final class AuthManager {
    static let shared = AuthManager()

    var isLoggedIn = false
    var currentUser: APIClient.UserProfile?
    var isLoading = false
    var errorMessage: String?

    init() {
        isLoggedIn = UserDefaults.standard.string(forKey: "auth_token") != nil
        if isLoggedIn {
            Task { await loadProfile() }
        }
    }

    func register(email: String, username: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await APIClient.shared.register(email: email, username: username, password: password)
            currentUser = response.user
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func login(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let response = try await APIClient.shared.login(email: email, password: password)
            currentUser = response.user
            isLoggedIn = true
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func logout() async {
        await APIClient.shared.logout()
        currentUser = nil
        isLoggedIn = false
    }

    func loadProfile() async {
        do {
            currentUser = try await APIClient.shared.me()
        } catch {
            // Token expired
            await logout()
        }
    }
}
