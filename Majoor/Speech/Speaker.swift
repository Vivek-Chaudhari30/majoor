import AVFoundation
import CryptoKit
import Foundation

/// Text to speech. Single swappable entry point: `Speaker.speak(_:)`.
///
/// 1. OpenAI `gpt-4o-mini-tts` (natural voice). Clips are cached on disk by
///    text + voice, so repeated replies ("Opening Gmail") are free and instant.
/// 2. Fallback when offline / no key / OpenAI fails: the best installed macOS
///    voice (Premium > Enhanced > default, never novelty voices).
///
/// Settings (UserDefaults): `ttsEngine` = "openai" (default) | "system",
/// `ttsVoice` = OpenAI voice name (default "marin"), `spokenReplies` =
/// true (default) | false (replies stay on the notch pill, nothing is said).
@MainActor
enum Speaker {
    static let engineKey = "ttsEngine"
    static let voiceKey = "ttsVoice"
    static let spokenRepliesKey = "spokenReplies"
    static let defaultVoice = "marin"

    /// Off: replies are shown on the notch pill instead of spoken.
    static var spokenReplies: Bool {
        UserDefaults.standard.object(forKey: spokenRepliesKey) as? Bool ?? true
    }

    /// OpenAI voices for gpt-4o-mini-tts. Marin and Cedar are OpenAI's
    /// highest-quality voices, so they lead the list.
    static let openAIVoices: [(id: String, label: String)] = [
        ("marin", "Marin"), ("cedar", "Cedar"), ("coral", "Coral"), ("nova", "Nova"),
        ("sage", "Sage"), ("shimmer", "Shimmer"), ("alloy", "Alloy"), ("ash", "Ash"),
        ("ballad", "Ballad"), ("echo", "Echo"), ("fable", "Fable"), ("onyx", "Onyx"),
        ("verse", "Verse")
    ]
    static let previewLine = "Hi, I'm Majoor. This is how I'll sound."

    /// Pick an OpenAI voice (nil = the offline Mac voice) and play a sample.
    static func choose(openAIVoice: String?) {
        if let v = openAIVoice {
            UserDefaults.standard.set("openai", forKey: engineKey)
            UserDefaults.standard.set(v, forKey: voiceKey)
        } else {
            UserDefaults.standard.set("system", forKey: engineKey)
        }
        Task { await speak(previewLine, sample: true) }
    }

    private static let model = "gpt-4o-mini-tts"
    private static let instructions = """
    You are Majoor, a friendly Mac assistant. Speak naturally and warmly, like a \
    helpful friend: relaxed, upbeat, clear, at a brisk conversational pace. \
    Keep it light and never robotic or overly dramatic.
    """

    private static var generation = 0
    private static var player: AVAudioPlayer?
    private static let synth = AVSpeechSynthesizer()
    /// Lives as long as `synth`. TextToSpeech delivers didCancel
    /// asynchronously after stopSpeaking(), so a delegate freed in stop()
    /// crashed (EXC_BAD_ACCESS in objc_retain) when you switched from the Mac
    /// voice to OpenAI mid-sentence or pressed push-to-talk during a reply.
    private static let synthDelegate = SynthDelegate()
    private static var finisher: Finisher?

    /// Speak the given text and resume only after the speech finishes
    /// (or is stopped). Any in-progress utterance is cancelled first.
    /// `sample` = a voice preview the user asked for, spoken even when
    /// spoken replies are off.
    static func speak(_ text: String, sample: Bool = false) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        stop()
        generation += 1
        let myGeneration = generation

        // Recording mode: never speak into a take. Leave the reply on the pill
        // for a moment instead of saying it out loud.
        if RecordingModeController.shared.isOn {
            Log.info("Recording mode: reply shown, not spoken.")
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            return
        }
        // Spoken replies off: same as Recording mode, but long replies stay a
        // little longer so they can be read.
        if !sample && !spokenReplies {
            Log.info("Spoken replies off: reply shown, not spoken.")
            let seconds = min(8, max(3, Double(trimmed.count) * 0.06))
            try? await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            return
        }
        Log.info("Speaking: \(trimmed)")

        if useOpenAI, let audio = await openAIAudio(for: trimmed) {
            // A newer speak()/stop() arrived while we were fetching.
            guard myGeneration == generation else { return }
            if await play(audio) { return }
        }
        guard myGeneration == generation else { return }
        await speakWithSystemVoice(trimmed)
    }

    static func stop() {
        generation += 1
        player?.stop()
        player = nil
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate) }
        finisher?.finish()
        finisher = nil
    }

    // MARK: - OpenAI

    private static var useOpenAI: Bool {
        (UserDefaults.standard.string(forKey: engineKey) ?? "openai") == "openai"
    }

    private static var voice: String {
        let v = UserDefaults.standard.string(forKey: voiceKey) ?? ""
        return v.isEmpty ? defaultVoice : v
    }

    private static func openAIAudio(for text: String) async -> Data? {
        let voice = self.voice
        let cacheURL = TTSCache.url(for: text, voice: voice, model: model, instructions: instructions)
        if let cached = try? Data(contentsOf: cacheURL) {
            Log.info("TTS cache hit.")
            try? FileManager.default.setAttributes([.modificationDate: Date()], ofItemAtPath: cacheURL.path)
            return cached
        }
        guard let key = Config.openAIKey else { return nil }
        do {
            let started = Date()
            let audio = try await OpenAIClient(apiKey: key)
                .speech(text: text, voice: voice, instructions: instructions, model: model)
            Log.info(String(format: "TTS fetched in %.2fs (%d bytes).",
                            Date().timeIntervalSince(started), audio.count))
            TTSCache.store(audio, at: cacheURL, text: text)
            return audio
        } catch {
            Log.warn("OpenAI TTS failed, using system voice: \(error.localizedDescription)")
            return nil
        }
    }

    /// Returns false if the audio couldn't be played (caller falls back).
    private static func play(_ audio: Data) async -> Bool {
        let p: AVAudioPlayer
        do {
            p = try AVAudioPlayer(data: audio)
        } catch {
            Log.warn("Couldn't decode TTS audio: \(error.localizedDescription)")
            return false
        }
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            let f = Finisher(cont)
            finisher = f
            p.delegate = f
            player = p
            if !p.play() { f.finish() }
        }
        player = nil
        return true
    }

    // MARK: - System voice fallback

    private static func speakWithSystemVoice(_ text: String) async {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = bestSystemVoice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 1.02
        await withCheckedContinuation { (cont: CheckedContinuation<Void, Never>) in
            let f = Finisher(cont)
            finisher = f
            synthDelegate.track(utterance, f)
            synth.delegate = synthDelegate
            synth.speak(utterance)
        }
    }

    /// Highest-quality installed English voice, preferring the user's locale.
    private static let bestSystemVoice: AVSpeechSynthesisVoice? = {
        let preferred = Locale.current.identifier.replacingOccurrences(of: "_", with: "-")
        let candidates = AVSpeechSynthesisVoice.speechVoices().filter {
            $0.language.hasPrefix("en") && !$0.voiceTraits.contains(.isNoveltyVoice)
        }
        func rank(_ v: AVSpeechSynthesisVoice) -> Int {
            let q: Int
            switch v.quality {
            case .premium:  q = 3
            case .enhanced: q = 2
            default:        q = 1
            }
            let locale = v.language == preferred ? 2 : (v.language == "en-US" ? 1 : 0)
            return q * 10 + locale
        }
        let best = candidates.max { rank($0) < rank($1) }
        if let best { Log.info("System voice: \(best.name) (\(best.language), quality \(best.quality.rawValue))") }
        return best ?? AVSpeechSynthesisVoice(language: "en-US")
    }()
}

/// The synthesizer's one delegate. Finishes only the utterance it was given,
/// so a late didCancel for a stopped utterance can't end the next one.
private final class SynthDelegate: NSObject, AVSpeechSynthesizerDelegate {
    private let lock = NSLock()
    private var utterance: AVSpeechUtterance?
    private var finisher: Finisher?

    func track(_ u: AVSpeechUtterance, _ f: Finisher) {
        lock.lock(); utterance = u; finisher = f; lock.unlock()
    }

    private func done(_ u: AVSpeechUtterance) {
        lock.lock()
        let f = u === utterance ? finisher : nil
        if f != nil { utterance = nil; finisher = nil }
        lock.unlock()
        f?.finish()
    }

    func speechSynthesizer(_ s: AVSpeechSynthesizer, didFinish u: AVSpeechUtterance) { done(u) }
    func speechSynthesizer(_ s: AVSpeechSynthesizer, didCancel u: AVSpeechUtterance) { done(u) }
}

/// Resumes a speak() continuation exactly once: on finish, error, or stop().
private final class Finisher: NSObject, AVAudioPlayerDelegate {
    private var cont: CheckedContinuation<Void, Never>?
    private let lock = NSLock()

    init(_ cont: CheckedContinuation<Void, Never>) { self.cont = cont }

    func finish() {
        lock.lock(); let c = cont; cont = nil; lock.unlock()
        c?.resume()
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { finish() }
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) { finish() }
}

/// On-disk clip cache: ~/Library/Caches/Majoor/tts/<sha256>.mp3.
/// Only short replies are cached (those are the ones that repeat); the
/// folder is trimmed to the most recent `maxFiles`.
enum TTSCache {
    private static let maxChars = 160
    private static let maxFiles = 400

    static let dir: URL = {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        return base.appendingPathComponent("Majoor/tts", isDirectory: true)
    }()

    static func url(for text: String, voice: String, model: String, instructions: String) -> URL {
        let key = "\(model)|\(voice)|\(instructions)|\(text.lowercased())"
        let hash = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        return dir.appendingPathComponent("\(hash).mp3")
    }

    static func store(_ audio: Data, at url: URL, text: String) {
        guard text.count <= maxChars else { return }
        let fm = FileManager.default
        try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        try? audio.write(to: url, options: .atomic)
        prune()
    }

    static func clear() {
        try? FileManager.default.removeItem(at: dir)
    }

    /// Clips on disk and their total size in bytes.
    static func usage() -> (files: Int, bytes: Int64) {
        let files = (try? FileManager.default.contentsOfDirectory(
            at: dir, includingPropertiesForKeys: [.fileSizeKey])) ?? []
        let bytes = files.reduce(Int64(0)) {
            $0 + Int64((try? $1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0)
        }
        return (files.count, bytes)
    }

    private static func prune() {
        let fm = FileManager.default
        guard let files = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.contentModificationDateKey]),
              files.count > maxFiles else { return }
        let sorted = files.sorted {
            let a = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            let b = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
            return a > b
        }
        for f in sorted.dropFirst(maxFiles) { try? fm.removeItem(at: f) }
    }
}
