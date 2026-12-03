import Foundation
import Security

enum Config {
    /// OpenAI API key. Resolved on EACH access (not cached) so that the
    /// onboarding flow's API-key step takes effect without a relaunch.
    ///   1. ~/.majoor/config.json  →  { "openai_api_key": "sk-..." }
    ///   2. OPENAI_API_KEY environment variable
    static var openAIKey: String? {
        #if DEBUG
        // Test builds: behave as if no key were set (onboarding / ⌃⌥ alert).
        if ProcessInfo.processInfo.environment["MAJOOR_DEBUG_NO_KEY"] == "1" { return nil }
        #endif
        let fm = FileManager.default
        let configURL = fm.homeDirectoryForCurrentUser.appendingPathComponent(".majoor/config.json")

        if let data = try? Data(contentsOf: configURL),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let key = json["openai_api_key"] as? String,
           !key.isEmpty {
            return key
        }
        if let env = ProcessInfo.processInfo.environment["OPENAI_API_KEY"], !env.isEmpty {
            return env
        }
        return nil
    }

    /// Persist the user's API key to ~/.majoor/config.json (0700 dir, 0600 file).
    /// Used by the onboarding flow.
    @discardableResult
    static func saveAPIKey(_ key: String) -> Bool {
        let fm = FileManager.default
        let dir = fm.homeDirectoryForCurrentUser.appendingPathComponent(".majoor", isDirectory: true)
        let file = dir.appendingPathComponent("config.json")

        do {
            if !fm.fileExists(atPath: dir.path) {
                try fm.createDirectory(at: dir,
                                       withIntermediateDirectories: true,
                                       attributes: [.posixPermissions: 0o700])
            }
            let payload: [String: Any] = ["openai_api_key": key]
            let data = try JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted])
            try data.write(to: file, options: .atomic)
            try? fm.setAttributes([.posixPermissions: 0o600], ofItemAtPath: file.path)
            return true
        } catch {
            Log.error("Failed to save API key: \(error.localizedDescription)")
            return false
        }
    }

    // MARK: - Moving the key back out of the Keychain (one time)

    /// v1.8.0 kept the key in the login Keychain (service `com.majoor.app`,
    /// account `openai`) and emptied config.json. Majoor no longer uses the
    /// Keychain: at launch, a key found there is written back to config.json,
    /// read back, and only then is the Keychain item deleted. Nothing happens
    /// when config.json already has a key or there is no item. Any failure
    /// leaves the Keychain item alone, so the key is never lost.
    static func moveKeyOutOfKeychainIfNeeded() {
        let item: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.majoor.app",
            kSecAttrAccount as String: "openai"
        ]
        var query = item
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var out: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &out) == errSecSuccess,
              let data = out as? Data,
              let key = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines),
              !key.isEmpty else { return }

        if fileKey() == nil {
            guard saveAPIKey(key), fileKey() == key else {
                Log.error("Couldn't write the OpenAI key back to config.json; leaving it in the Keychain.")
                return
            }
            Log.info("Moved the OpenAI key from the Keychain back to ~/.majoor/config.json.")
        }
        let status = SecItemDelete(item as CFDictionary)
        Log.info(status == errSecSuccess ? "Removed Majoor's Keychain item."
                                         : "Couldn't remove Majoor's Keychain item (status \(status)).")
    }

    /// The key saved in ~/.majoor/config.json, if any.
    private static func fileKey() -> String? {
        let url = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".majoor/config.json")
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let key = json["openai_api_key"] as? String, !key.isEmpty else { return nil }
        return key
    }
}
