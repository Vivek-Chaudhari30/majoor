import AppKit
import Combine

/// Shared UI state for the notch island: expanded or not, which tab, and the
/// geometry of the display it's currently on.
@MainActor
final class NotchState: ObservableObject {
    enum Tab: String, CaseIterable, Identifiable {
        case home = "Home"
        case shelf = "Shelf"
        case assistant = "Assistant"
        case agents = "Agents"
        case notes = "Notes"
        case prompter = "Prompter"
        case stats = "Stats"
        var id: String { rawValue }

        /// Reads a stored or typed tab name, including names from older
        /// builds: the Assistant tab was "History", then "Recents". Anything
        /// unknown falls back to Home so nobody lands on a missing tab.
        init(stored raw: String) {
            if let tab = Tab(rawValue: raw) { self = tab; return }
            switch raw.lowercased() {
            case "history", "recents", "assistant", "voice", "clipboard": self = .assistant
            default: self = Tab.allCases.first { $0.rawValue.lowercased() == raw.lowercased() } ?? .home
            }
        }

        var symbol: String {
            switch self {
            case .home: return "square.grid.2x2"
            case .shelf: return "tray.full"
            case .assistant: return "person.wave.2"
            case .agents: return "sparkles"
            case .notes: return "note.text"
            case .prompter: return "text.alignleft"
            case .stats: return "gauge.with.dots.needle.33percent"
            }
        }
    }

    static let shared = NotchState()

    @Published var isExpanded = false
    @Published var tab: Tab = .home

    /// Width of the hardware notch (0 on displays without one).
    @Published var notchWidth: CGFloat = 0
    /// Height of the top band: the notch height, or the menu-bar height on
    /// displays without a notch.
    @Published var notchHeight: CGFloat = 32

    /// Measured size of the visible island, reported by SwiftUI. Used by the
    /// panel for hover hit-testing. Not @Published to avoid layout feedback loops.
    var islandSize: CGSize = .zero

    private init() {}
}
