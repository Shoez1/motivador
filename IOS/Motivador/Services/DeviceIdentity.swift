import Foundation
import Security

enum DeviceIdentity {
    private static let service = "com.mtsproduction.motivador.device"
    private static let account = "device-id"
    private static let defaultsKey = "motivador_device_id_fallback"

    static let id: String = {
        if let existing = readKeychain(), existing.count >= 6 {
            return existing
        }

        if let stored = UserDefaults.standard.string(forKey: defaultsKey), stored.count >= 6 {
            _ = saveKeychain(stored)
            return stored
        }

        let generated = UUID().uuidString
        if !saveKeychain(generated) {
            UserDefaults.standard.set(generated, forKey: defaultsKey)
        }
        return generated
    }()

    private static func readKeychain() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess,
              let data = item as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        return value
    }

    @discardableResult
    private static func saveKeychain(_ value: String) -> Bool {
        let data = Data(value.utf8)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlock
        ]

        let addStatus = SecItemAdd(query as CFDictionary, nil)
        if addStatus == errSecDuplicateItem {
            let updateQuery: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account
            ]
            let attributes: [String: Any] = [kSecValueData as String: data]
            let updateStatus = SecItemUpdate(updateQuery as CFDictionary, attributes as CFDictionary)
            return updateStatus == errSecSuccess
        }
        return addStatus == errSecSuccess
    }
}
