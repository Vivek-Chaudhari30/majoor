import AppKit
import Combine

/// Shared UI state for the notch island: expanded or not, which tab, and the
/// geometry of the display it's currently on.
@MainActor
final class NotchState: ObservableObject {
    enum Tab: String, CaseIterable, Identifiable {
        case home = "Home"
        case shelf = "Shelf"
        case recents = "Recents"
        case agents = "Agents"
        case notes = "Notes"
        case prompter = "Prompter"
        case stats = "Stats"
        var id: String { rawValue }

        var symbol: String {
            switch self {
            case .home: return "square.grid.2x2"
            case .shelf: return "tray.full"
            case .recents: return "clock.arrow.circlepath"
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
