import Foundation
import AVFoundation
import AppKit

@MainActor
final class OnboardingState: ObservableObject {
    /// Welcome → what it does → permissions → (optional) key → try it.
    /// Only voice needs the key and the two permissions; everything else in
    /// the notch works without them, so no step blocks Continue.
    enum Step: Int, CaseIterable {
        case welcome = 0
        case tour
        case permissions
        case apiKey
        case tryIt

        var title: String {
            switch self {
            case .welcome:     return "Welcome to Majoor"
            case .tour:        return "What Majoor does"
            case .permissions: return "Permissions"
            case .apiKey:      return "Voice (optional)"
            case .tryIt:       return "Try it"
            }
        }
    }

    /// Optional intro video shown on the tour step (a 45–60 s screen
    /// recording: hover the notch, drop a file on the shelf, hold ⌃⌥ and
    /// say "open Safari"). nil = the animated notch illustration instead.
    /// Point it at an HLS / MP4 URL (e.g. Mux or the GitHub release) to enable.
    static let introVideoURL: URL? = nil

    @Published var step: Step = .welcome
    @Published var keyInput: String = ""
    @Published var hotkeyFiredOnce: Bool = false
    /// The notch opened under the pointer while onboarding was up.
    @Published var notchOpenedOnce: Bool = false
    @Published var lastError: String = ""
    /// The user chose "Skip, no voice for now" on the key step.
    @Published var skippedKey: Bool = false

    static let shared = OnboardingState()
    private init() {}

    // MARK: - Onboarded sentinel

    private static var sentinelURL: URL {
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".majoor/.onboarded")
    }

    static var isOnboarded: Bool {
        FileManager.default.fileExists(atPath: sentinelURL.path)
    }

    static func markOnboarded() {
        let url = sentinelURL
        let dir = url.deletingLastPathComponent()
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true,
                                                 attributes: [.posixPermissions: 0o700])
        try? Data().write(to: url)
        Log.info("Onboarding sentinel written → \(url.path)")
    }

    // MARK: - Per-step status

    var micGranted: Bool {
        AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
    }

    var micDenied: Bool {
        let s = AVCaptureDevice.authorizationStatus(for: .audio)
        return s == .denied || s == .restricted
    }

    var accessibilityGranted: Bool {
        AXIsProcessTrusted()
    }

    var apiKeyConfigured: Bool {
        guard let key = Config.openAIKey else { return false }
        return Self.looksLikeKey(key)
    }

    var voiceReady: Bool { micGranted && accessibilityGranted && apiKeyConfigured }

    static func looksLikeKey(_ key: String) -> Bool {
        let k = key.trimmingCharacters(in: .whitespacesAndNewlines)
        return k.hasPrefix("sk-") && k.count >= 20 && !k.contains(" ")
    }

    // MARK: - Key check

    enum KeyCheck: Equatable {
        case ok
        case invalid           // 401
        case noCredit          // 429 insufficient_quota
        case unreachable       // offline / timeout: saved anyway
        case other(Int)
    }

    /// One cheap authenticated request (`GET /v1/models`, free) to tell a
    /// typo'd or revoked key from a good one before we save it.
    static func check(key: String) async -> KeyCheck {
        var req = URLRequest(url: URL(string: "https://api.openai.com/v1/models")!)
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        req.timeoutInterval = 8
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            switch code {
            case 200: return .ok
            case 401, 403: return .invalid
            case 429:
                return String(data: data, encoding: .utf8)?.contains("insufficient_quota") == true ? .noCredit : .ok
            default: return .other(code)
            }
        } catch {
            return .unreachable
        }
    }

    // MARK: - Navigation

    func advance() {
        if let next = Step(rawValue: step.rawValue + 1) {
            step = next
        }
    }

    func goBack() {
        if let prev = Step(rawValue: step.rawValue - 1) {
            step = prev
        }
    }

    func reset() {
        step = .welcome
        keyInput = ""
        hotkeyFiredOnce = false
        notchOpenedOnce = false
        skippedKey = false
        lastError = ""
    }
}
