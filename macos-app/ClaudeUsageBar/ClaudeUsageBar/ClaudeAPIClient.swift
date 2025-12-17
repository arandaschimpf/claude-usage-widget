import Foundation

struct UsageData: Codable {
    let fiveHour: UsageLimit
    let sevenDay: UsageLimit

    enum CodingKeys: String, CodingKey {
        case fiveHour = "five_hour"
        case sevenDay = "seven_day"
    }
}

struct UsageLimit: Codable {
    let utilization: Double
    let resetsAt: String?

    enum CodingKeys: String, CodingKey {
        case utilization
        case resetsAt = "resets_at"
    }
}

struct Organization: Codable {
    let uuid: String
    let id: String?
}

enum ClaudeAPIError: LocalizedError {
    case notLoggedIn
    case unauthorized
    case networkError
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .notLoggedIn:
            return "Not logged in. Please login to Claude.ai first."
        case .unauthorized:
            return "Session expired. Please login again."
        case .networkError:
            return "Network error. Please check your connection."
        case .invalidResponse:
            return "Invalid response from server."
        }
    }
}

@MainActor
class ClaudeAPIClient: ObservableObject {
    @Published var isLoggedIn = false
    @Published var currentUsage: UsageData?
    @Published var errorMessage: String?

    private let keychainManager = KeychainManager.shared
    private var sessionKey: String?
    private var organizationId: String?

    init() {
        loadCredentials()
    }

    func loadCredentials() {
        sessionKey = keychainManager.getSessionKey()
        organizationId = keychainManager.getOrganizationId()
        isLoggedIn = sessionKey != nil && organizationId != nil
    }

    func saveCredentials(sessionKey: String, organizationId: String) {
        self.sessionKey = sessionKey
        self.organizationId = organizationId
        keychainManager.saveSessionKey(sessionKey)
        keychainManager.saveOrganizationId(organizationId)
        isLoggedIn = true
    }

    func clearCredentials() {
        sessionKey = nil
        organizationId = nil
        keychainManager.deleteSessionKey()
        keychainManager.deleteOrganizationId()
        isLoggedIn = false
        currentUsage = nil
    }

    func fetchUsage() async throws -> UsageData {
        guard let sessionKey = sessionKey, let organizationId = organizationId else {
            throw ClaudeAPIError.notLoggedIn
        }

        let urlString = "https://claude.ai/api/organizations/\(organizationId)/usage"
        guard let url = URL(string: urlString) else {
            throw ClaudeAPIError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.setValue("sessionKey=\(sessionKey)", forHTTPHeaderField: "Cookie")
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                    clearCredentials()
                    throw ClaudeAPIError.unauthorized
                }

                if httpResponse.statusCode != 200 {
                    throw ClaudeAPIError.networkError
                }
            }

            let decoder = JSONDecoder()
            let usage = try decoder.decode(UsageData.self, from: data)
            currentUsage = usage
            errorMessage = nil
            return usage
        } catch let error as ClaudeAPIError {
            errorMessage = error.errorDescription
            throw error
        } catch {
            errorMessage = "Failed to fetch usage data"
            throw ClaudeAPIError.networkError
        }
    }

    func fetchOrganizations(sessionKey: String) async throws -> String {
        let urlString = "https://claude.ai/api/organizations"
        guard let url = URL(string: urlString) else {
            throw ClaudeAPIError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.setValue("sessionKey=\(sessionKey)", forHTTPHeaderField: "Cookie")
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")

        do {
            let (data, response) = try await URLSession.shared.data(for: request)

            if let httpResponse = response as? HTTPURLResponse {
                if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                    throw ClaudeAPIError.unauthorized
                }
            }

            let decoder = JSONDecoder()
            let organizations = try decoder.decode([Organization].self, from: data)

            guard let firstOrg = organizations.first else {
                throw ClaudeAPIError.invalidResponse
            }

            return firstOrg.uuid
        } catch {
            throw ClaudeAPIError.networkError
        }
    }
}
