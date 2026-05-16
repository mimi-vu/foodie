import Foundation
import Security

/// Tiny wrapper over the iOS Keychain for storing the auth refresh token.
/// We deliberately keep this small and synchronous — only a couple of strings
/// ever live here.
enum Keychain {
    enum Key: String {
        case accessToken = "app.foodie.token.access"
        case refreshToken = "app.foodie.token.refresh"
        case userJSON = "app.foodie.user.json"
    }

    @discardableResult
    static func set(_ value: String?, for key: Key) -> Bool {
        let account = key.rawValue
        // Always start by deleting — keeps add/update logic trivial.
        let deleteQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
        ]
        SecItemDelete(deleteQuery as CFDictionary)

        guard let value, let data = value.data(using: .utf8) else {
            return true
        }
        let attrs: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
        ]
        let status = SecItemAdd(attrs as CFDictionary, nil)
        return status == errSecSuccess
    }

    static func get(_ key: Key) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key.rawValue,
            kSecReturnData as String: kCFBooleanTrue as Any,
            kSecMatchLimit as String: kSecMatchLimitOne,
        ]
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess,
              let data = item as? Data,
              let s = String(data: data, encoding: .utf8) else {
            return nil
        }
        return s
    }

    static func clearAll() {
        for k in [Key.accessToken, .refreshToken, .userJSON] {
            set(nil, for: k)
        }
    }
}
