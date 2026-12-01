import Foundation
import Combine

@MainActor
final class AppState: ObservableObject {
    enum Phase: String {
        case idle
        case listening
        case transcribing
        case thinking
        case executing
        case speaking
    }

    @Published var phase: Phase = .idle
    @Published var lastReply: String = ""
    /// Live mic input level while listening, 0…1. Drives the notch waveform.
    @Published var micLevel: Float = 0
    /// The current hold is a dictation (⌃⌥⇧): words go into the focused field.
    @Published var isDictating = false

    static let shared = AppState()
    private init() {}
}
