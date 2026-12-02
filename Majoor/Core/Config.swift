import Foundation
import Security

enum Config {
    /// OpenAI API key, looked up in this order:
    ///   1. the login Keychain (service `com.majoor.app`, account `openai`)
    ///   2. the `OPENAI_API_KEY` environment variable (development)
    ///   3. `~/.majoor/config.json` → `{ "openai_api_key": "sk-..." }`
    ///      (where versions before the Keychain move saved it;
    ///      `migrateLegacyKeyIfNeeded` moves it into the Keychain at launch,
    ///      so this only matters if that move failed)
    /// A key that was found is kept in memory, so the Keychain is read once.
    /// A missing key is looked up again on each access, so onboarding's key
    /// step takes effect without a relaunch.
    static var openAIKey: String? {
        #if DEBUG
        // Test builds: behave as if no key were set (onboarding / ⌃⌥ alert).
        if ProcessInfo.processInfo.environment["MAJOOR_DEBUG_NO_KEY"] == "1" { return nil }
        #endif
        if let key = cached { return key }
        let found = KeychainKey.read() ?? environmentKey ?? legacyFileKey(at: configURL)
        if let found { cached = found }
        return found
    }

    /// Where the key comes from right now (Settings shows it).
    enum KeySource: Equatable { case keychain, environment, file, none }

    static var keySource: KeySource {
        #if DEBUG
        if ProcessInfo.processInfo.environment["MAJOOR_DEBUG_NO_KEY"] == "1" { return .none }
        #endif
        if KeychainKey.read() != nil { return .keychain }
        if environmentKey != nil { return .environment }
        if legacyFileKey(at: configURL) != nil { return .file }
        return .none
    }

    /// "sk-…a1b2": enough to tell keys apart, never the whole key.
    static func maskedKey(_ key: String) -> String {
        guard key.count > 10 else { return "sk-…" }
        return "sk-…" + key.suffix(4)
    }

    /// Save the user's key in the Keychain (used by onboarding). Any copy
    /// left in `~/.majoor/config.json` is removed once the Keychain has it.
    @discardableResult
    static func saveAPIKey(_ key: String) -> Bool {
        let key = key.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty, KeychainKey.write(key), KeychainKey.read() == key else {
            Log.error("Failed to save the OpenAI key to the Keychain.")
            return false
        }
        cached = key
        removeLegacyFileKeys()
        Log.info("OpenAI key saved to the Keychain.")
        return true
    }

    /// Forget the key everywhere Majoor stores it (Settings → Remove).
    /// The `OPENAI_API_KEY` environment variable, if set, still applies.
    @discardableResult
    static func removeAPIKey() -> Bool {
        let ok = KeychainKey.delete()
        removeLegacyFileKeys()
        cached = nil
        Log.info(ok ? "OpenAI key removed." : "Failed to remove the OpenAI key from the Keychain.")
        return ok
    }

    /// Launch step: move a key from `~/.majoor/config.json` into the
    /// Keychain. That's where versions before the Keychain move saved it,
    /// and where the install docs say to write one by hand, so a key in
    /// config.json is the newest intent and replaces a Keychain key.
    /// `config.json.backup` (a stale plaintext copy) is only used when the
    /// Keychain has no key. File copies are removed only after the Keychain
    /// item reads back identical, so a failure never loses the key.
    static func migrateLegacyKeyIfNeeded() {
        let fromConfig = legacyFileKey(at: configURL)
        let fromBackup = legacyFileKey(at: backupURL)
        guard fromConfig != nil || fromBackup != nil else { return }

        let existing = KeychainKey.read()
        if let wanted = fromConfig ?? (existing == nil ? fromBackup : nil), wanted != existing {
            guard KeychainKey.write(wanted), KeychainKey.read() == wanted else {
                Log.error("Couldn't move the OpenAI key into the Keychain; config.json left as it is.")
                return
            }
            Log.info(existing == nil ? "Moved the OpenAI key from config.json into the Keychain."
                                     : "Replaced the Keychain's OpenAI key with the one in config.json.")
        }
        cached = nil
        removeLegacyFileKeys()
    }

    // MARK: - Private

    private static let lock = NSLock()
    private static var _cached: String?
    private static var cached: String? {
        get { lock.lock(); defer { lock.unlock() }; return _cached }
        set { lock.lock(); _cached = newValue; lock.unlock() }
    }

    private static var environmentKey: String? {
        guard let env = ProcessInfo.processInfo.environment["OPENAI_API_KEY"], !env.isEmpty else { return nil }
        return env
    }

    /// `~/.majoor`, or `$MAJOOR_DIR` (test builds run against a scratch folder).
    private static var majoorDir: URL {
        if let dir = ProcessInfo.processInfo.environment["MAJOOR_DIR"], !dir.isEmpty {
            return URL(fileURLWithPath: dir, isDirectory: true)
        }
        return FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".majoor", isDirectory: true)
    }
    private static var configURL: URL { majoorDir.appendingPathComponent("config.json") }
    private static var backupURL: URL { majoorDir.appendingPathComponent("config.json.backup") }

    private static func legacyFileKey(at url: URL) -> String? {
        guard let data = try? Data(contentsOf: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let raw = json["openai_api_key"] as? String else { return nil }
        let key = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        return key.isEmpty ? nil : key
    }

    /// Drop `openai_api_key` from config.json and its backup. A file with
    /// nothing else in it is deleted; any other settings in it are kept.
    private static func removeLegacyFileKeys() {
        for url in [configURL, backupURL] {
            guard let data = try? Data(contentsOf: url),
                  var json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  json["openai_api_key"] != nil else { continue }
            json.removeValue(forKey: "openai_api_key")
            do {
                if json.isEmpty {
                    try FileManager.default.removeItem(at: url)
                } else {
                    let out = try JSONSerialization.data(withJSONObject: json, options: [.prettyPrinted, .sortedKeys])
                    try out.write(to: url, options: .atomic)
                    try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
                }
                Log.info("Removed the plaintext OpenAI key from \(url.lastPathComponent).")
            } catch {
                Log.error("Couldn't remove the key from \(url.lastPathComponent): \(error.localizedDescription)")
            }
        }
    }
}

/// The OpenAI key as a generic password in the login Keychain. macOS lets
/// Majoor (matched by its code signature) read it without asking; any other
/// program gets a "wants to use your keychain" prompt instead of the key.
enum KeychainKey {
    static let service: String = {
        #if DEBUG
        // Test builds can use their own item and leave the real one alone.
        if let s = ProcessInfo.processInfo.environment["MAJOOR_KEYCHAIN_SERVICE"], !s.isEmpty { return s }
        #endif
        return "com.majoor.app"
    }()
    static let account = "openai"

    private static var baseQuery: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account]
    }

    static func read() -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        guard status == errSecSuccess else {
            if status != errSecItemNotFound { Log.warn("Keychain read failed: \(message(status))") }
            return nil
        }
        guard let data = item as? Data, let key = String(data: data, encoding: .utf8), !key.isEmpty else { return nil }
        return key
    }

    static func write(_ key: String) -> Bool {
        let data = Data(key.utf8)
        var status = SecItemUpdate(baseQuery as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        if status == errSecItemNotFound {
            var add = baseQuery
            add[kSecValueData as String] = data
            add[kSecAttrLabel as String] = "Majoor OpenAI API key"
            add[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlocked
            status = SecItemAdd(add as CFDictionary, nil)
        }
        if status != errSecSuccess { Log.error("Keychain write failed: \(message(status))") }
        return status == errSecSuccess
    }

    static func delete() -> Bool {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            Log.error("Keychain delete failed: \(message(status))")
            return false
        }
        return true
    }

    private static func message(_ status: OSStatus) -> String {
        (SecCopyErrorMessageString(status, nil) as String?) ?? "OSStatus \(status)"
    }
}
