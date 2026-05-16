import Foundation

actor APIClient {
    static let shared = APIClient()

    private let baseURL = "http://localhost:3000/api"
    private var token: String? {
        get { UserDefaults.standard.string(forKey: "auth_token") }
        set { UserDefaults.standard.set(newValue, forKey: "auth_token") }
    }

    var isLoggedIn: Bool { token != nil }

    // MARK: - Auth

    struct AuthResponse: Codable {
        let token: String
        let user: UserProfile
    }

    struct UserProfile: Codable {
        let id: String
        let email: String
        let username: String
        let display_name: String?
        let avatar_emoji: String?
    }

    func register(email: String, username: String, password: String) async throws -> AuthResponse {
        let body: [String: Any] = ["email": email, "username": username, "password": password, "display_name": username]
        let response: AuthResponse = try await post("/auth/register", body: body)
        token = response.token
        return response
    }

    func login(email: String, password: String) async throws -> AuthResponse {
        let body: [String: Any] = ["email": email, "password": password]
        let response: AuthResponse = try await post("/auth/login", body: body)
        token = response.token
        return response
    }

    func me() async throws -> UserProfile {
        try await get("/auth/me")
    }

    func logout() {
        token = nil
        UserDefaults.standard.removeObject(forKey: "auth_token")
    }

    // MARK: - Challenges

    struct ServerChallenge: Codable {
        let id: String
        let name: String
        let emoji: String?
        let goal_count: Int?
        let current_count: Int?
        let is_reversed: Int?
        let category: String?
        let is_active: Int?
        let deadline: String?
        let created_at: String?
    }

    func getChallenges() async throws -> [ServerChallenge] {
        try await get("/challenges")
    }

    func createChallenge(name: String, emoji: String, goalCount: Int, isReversed: Bool, category: String) async throws -> ServerChallenge {
        let body: [String: Any] = [
            "name": name, "emoji": emoji, "goal_count": goalCount,
            "is_reversed": isReversed, "category": category
        ]
        return try await post("/challenges", body: body)
    }

    func incrementChallenge(id: String) async throws -> ServerChallenge {
        try await post("/challenges/\(id)/increment", body: [:])
    }

    func deleteChallenge(id: String) async throws {
        let _: [String: Bool] = try await delete("/challenges/\(id)")
    }

    // MARK: - Clubs

    struct ServerClub: Codable {
        let id: String
        let name: String
        let emoji: String?
        let challenge_name: String
        let member_count: Int?
    }

    struct ClubMember: Codable {
        let id: String
        let username: String
        let display_name: String?
        let avatar_emoji: String?
    }

    func getClubs() async throws -> [ServerClub] {
        try await get("/clubs")
    }

    func createClub(name: String, emoji: String, challengeName: String) async throws -> ServerClub {
        let body: [String: Any] = ["name": name, "emoji": emoji, "challenge_name": challengeName]
        return try await post("/clubs", body: body)
    }

    func joinClub(id: String) async throws {
        let _: [String: Bool] = try await post("/clubs/\(id)/join", body: [:])
    }

    func getClubMembers(id: String) async throws -> [ClubMember] {
        try await get("/clubs/\(id)/members")
    }

    // MARK: - Leaderboard

    struct LeaderboardEntry: Codable {
        let id: String
        let username: String
        let display_name: String?
        let avatar_emoji: String?
        let total_reps: Int?
        let completed: Int?
    }

    func getLeaderboard() async throws -> [LeaderboardEntry] {
        try await get("/leaderboard")
    }

    // MARK: - Friends

    struct Friend: Codable {
        let id: String
        let username: String
        let display_name: String?
        let avatar_emoji: String?
        let status: String?
    }

    func getFriends() async throws -> [Friend] {
        try await get("/friends")
    }

    func sendFriendRequest(username: String) async throws {
        let _: [String: Bool] = try await post("/friends/request", body: ["username": username])
    }

    // MARK: - Networking

    private func get<T: Decodable>(_ path: String) async throws -> T {
        var request = URLRequest(url: URL(string: baseURL + path)!)
        request.httpMethod = "GET"
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let http = response as? HTTPURLResponse
            throw APIError.serverError(http?.statusCode ?? 0, String(data: data, encoding: .utf8) ?? "")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func post<T: Decodable>(_ path: String, body: [String: Any]) async throws -> T {
        var request = URLRequest(url: URL(string: baseURL + path)!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let http = response as? HTTPURLResponse
            throw APIError.serverError(http?.statusCode ?? 0, String(data: data, encoding: .utf8) ?? "")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }

    private func delete<T: Decodable>(_ path: String) async throws -> T {
        var request = URLRequest(url: URL(string: baseURL + path)!)
        request.httpMethod = "DELETE"
        if let token { request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization") }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            let http = response as? HTTPURLResponse
            throw APIError.serverError(http?.statusCode ?? 0, String(data: data, encoding: .utf8) ?? "")
        }
        return try JSONDecoder().decode(T.self, from: data)
    }
}

enum APIError: LocalizedError {
    case serverError(Int, String)

    var errorDescription: String? {
        switch self {
        case .serverError(let code, let msg): return "Server error \(code): \(msg)"
        }
    }
}
