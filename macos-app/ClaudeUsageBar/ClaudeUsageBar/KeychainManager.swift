import Foundation
import Security

class KeychainManager {
    static let shared = KeychainManager()

    private let service = "com.claudeusage.menubar"
    private let sessionKeyAccount = "sessionKey"
    private let organizationIdAccount = "organizationId"

    private init() {}

    func saveSessionKey(_ key: String) {
        save(key, account: sessionKeyAccount)
    }

    func getSessionKey() -> String? {
        return get(account: sessionKeyAccount)
    }

    func deleteSessionKey() {
        delete(account: sessionKeyAccount)
    }

    func saveOrganizationId(_ id: String) {
        save(id, account: organizationIdAccount)
    }

    func getOrganizationId() -> String? {
        return get(account: organizationIdAccount)
    }

    func deleteOrganizationId() {
        delete(account: organizationIdAccount)
    }

    private func save(_ value: String, account: String) {
        guard let data = value.data(using: .utf8) else { return }

        // Delete existing item
        delete(account: account)

        // Create new item
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        SecItemAdd(query as CFDictionary, nil)
    }

    private func get(account: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var dataTypeRef: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &dataTypeRef)

        if status == errSecSuccess {
            if let data = dataTypeRef as? Data {
                return String(data: data, encoding: .utf8)
            }
        }

        return nil
    }

    private func delete(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        SecItemDelete(query as CFDictionary)
    }
}
