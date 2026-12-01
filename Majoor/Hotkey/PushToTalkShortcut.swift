import AppKit
import CoreGraphics

// MARK: - Physical modifier keys

/// The modifier keys that are physically down, read from one CGEvent.
/// Left and right are told apart with the device-dependent bits in the
/// event's flags (the same bits AppKit's NX_DEVICE…KEYMASK constants name).
struct PhysicalModifiers: OptionSet, Hashable {
    let rawValue: UInt16

    static let leftControl  = PhysicalModifiers(rawValue: 1 << 0)
    static let rightControl = PhysicalModifiers(rawValue: 1 << 1)
    static let leftOption   = PhysicalModifiers(rawValue: 1 << 2)
    static let rightOption  = PhysicalModifiers(rawValue: 1 << 3)
    static let leftShift    = PhysicalModifiers(rawValue: 1 << 4)
    static let rightShift   = PhysicalModifiers(rawValue: 1 << 5)
    static let leftCommand  = PhysicalModifiers(rawValue: 1 << 6)
    static let rightCommand = PhysicalModifiers(rawValue: 1 << 7)
    static let fn           = PhysicalModifiers(rawValue: 1 << 8)

    static let control: PhysicalModifiers = [.leftControl, .rightControl]
    static let option: PhysicalModifiers = [.leftOption, .rightOption]
    static let shift: PhysicalModifiers = [.leftShift, .rightShift]
    static let command: PhysicalModifiers = [.leftCommand, .rightCommand]

    // Device-dependent bits (IOKit's NX_DEVICE*KEYMASK).
    private static let deviceBits: [(UInt64, PhysicalModifiers)] = [
        (0x0000_0001, .leftControl), (0x0000_2000, .rightControl),
        (0x0000_0020, .leftOption), (0x0000_0040, .rightOption),
        (0x0000_0002, .leftShift), (0x0000_0004, .rightShift),
        (0x0000_0008, .leftCommand), (0x0000_0010, .rightCommand),
    ]

    init(rawValue: UInt16) { self.rawValue = rawValue }

    init(flags: CGEventFlags) {
        var keys: PhysicalModifiers = []
        let raw = flags.rawValue
        for (bit, key) in Self.deviceBits where raw & bit != 0 { keys.insert(key) }
        // Some sources (remote desktop, synthetic events) set only the
        // side-independent flag. Count it as the left key so it still matches
        // either-side chords.
        if flags.contains(.maskControl) && keys.isDisjoint(with: .control) { keys.insert(.leftControl) }
        if flags.contains(.maskAlternate) && keys.isDisjoint(with: .option) { keys.insert(.leftOption) }
        if flags.contains(.maskShift) && keys.isDisjoint(with: .shift) { keys.insert(.leftShift) }
        if flags.contains(.maskCommand) && keys.isDisjoint(with: .command) { keys.insert(.leftCommand) }
        if flags.contains(.maskSecondaryFn) { keys.insert(.fn) }
        self = keys
    }

    /// Each physical key on its own, in display order (⌃ ⌥ ⇧ ⌘ fn).
    var members: [PhysicalModifiers] {
        [.leftControl, .rightControl, .leftOption, .rightOption, .leftShift, .rightShift,
         .leftCommand, .rightCommand, .fn].filter { contains($0) }
    }
}

// MARK: - Shortcut

/// One key a push-to-talk chord needs. The plain cases accept either side;
/// the `left…` / `right…` cases need that exact key.
enum ChordKey: String, Codable, CaseIterable, Hashable {
    case control, option, shift, command
    case leftControl, rightControl, leftOption, rightOption
    case leftShift, rightShift, leftCommand, rightCommand
    case fn

    /// Physical keys that satisfy this one.
    var accepts: PhysicalModifiers {
        switch self {
        case .control: return .control
        case .option: return .option
        case .shift: return .shift
        case .command: return .command
        case .leftControl: return .leftControl
        case .rightControl: return .rightControl
        case .leftOption: return .leftOption
        case .rightOption: return .rightOption
        case .leftShift: return .leftShift
        case .rightShift: return .rightShift
        case .leftCommand: return .leftCommand
        case .rightCommand: return .rightCommand
        case .fn: return .fn
        }
    }

    fileprivate var order: Int {
        switch self {
        case .control, .leftControl, .rightControl: return 0
        case .option, .leftOption, .rightOption: return 1
        case .shift, .leftShift, .rightShift: return 2
        case .command, .leftCommand, .rightCommand: return 3
        case .fn: return 4
        }
    }

    fileprivate var glyph: String {
        switch order {
        case 0: return "⌃"
        case 1: return "⌥"
        case 2: return "⇧"
        case 3: return "⌘"
        default: return "fn"
        }
    }

    fileprivate var word: String {
        switch order {
        case 0: return "Control"
        case 1: return "Option"
        case 2: return "Shift"
        case 3: return "Command"
        default: return "Fn"
        }
    }

    fileprivate var side: String? {
        switch self {
        case .leftControl, .leftOption, .leftShift, .leftCommand: return "Left"
        case .rightControl, .rightOption, .rightShift, .rightCommand: return "Right"
        default: return nil
        }
    }

    /// The either-side key for a physical key (fn stays fn).
    static func family(of key: PhysicalModifiers) -> ChordKey {
        if !key.isDisjoint(with: .control) { return .control }
        if !key.isDisjoint(with: .option) { return .option }
        if !key.isDisjoint(with: .shift) { return .shift }
        if !key.isDisjoint(with: .command) { return .command }
        return .fn
    }

    /// The exact key for a single physical key.
    static func exact(_ key: PhysicalModifiers) -> ChordKey {
        switch key {
        case .leftControl: return .leftControl
        case .rightControl: return .rightControl
        case .leftOption: return .leftOption
        case .rightOption: return .rightOption
        case .leftShift: return .leftShift
        case .rightShift: return .rightShift
        case .leftCommand: return .leftCommand
        case .rightCommand: return .rightCommand
        default: return .fn
        }
    }
}

/// A modifier-only push-to-talk chord. Held = every key in `keys` is down
/// and no other modifier is. Stored in UserDefaults as e.g. "control+option".
struct PushToTalkShortcut: Hashable {
    let keys: [ChordKey]

    init(_ keys: [ChordKey]) {
        self.keys = Array(Set(keys)).sorted { ($0.order, $0.rawValue) < ($1.order, $1.rawValue) }
    }

    static let `default` = PushToTalkShortcut([.control, .option])

    struct Preset: Identifiable {
        let id: String
        let shortcut: PushToTalkShortcut
        var note: String? = nil
    }

    static let presets: [Preset] = [
        Preset(id: "ctrl-option", shortcut: .default),
        Preset(id: "ctrl-shift", shortcut: .init([.control, .shift])),
        Preset(id: "option-command", shortcut: .init([.option, .command])),
        Preset(id: "ctrl-command", shortcut: .init([.control, .command])),
        Preset(id: "right-option", shortcut: .init([.rightOption]),
               note: "Right ⌥ alone. Typing special characters with it cancels the hold."),
        Preset(id: "right-command", shortcut: .init([.rightCommand]),
               note: "Right ⌘ alone. ⌘ shortcuts typed with it cancel the hold."),
        Preset(id: "fn", shortcut: .init([.fn]),
               note: "Apple keyboards only. Set Keyboard → “Press 🌐 key to” Do Nothing."),
    ]

    var presetID: String? { Self.presets.first { $0.shortcut == self }?.id }

    // MARK: Matching

    /// Every physical key this chord can use.
    var allowed: PhysicalModifiers { keys.reduce(into: []) { $0.formUnion($1.accepts) } }

    /// All required keys are down (extras may be down too).
    func requiredDown(in down: PhysicalModifiers) -> Bool {
        !keys.isEmpty && keys.allSatisfy { !down.isDisjoint(with: $0.accepts) }
    }

    /// A modifier outside the chord is down. fn only counts for chords that
    /// use it: macOS sets the fn flag for arrow / function keys on some
    /// keyboards, and the ⌃⌥ monitor has always ignored it.
    func hasExtras(in down: PhysicalModifiers) -> Bool {
        var others = down.subtracting(allowed)
        if !usesFn { others.remove(.fn) }
        return !others.isEmpty
    }

    // MARK: Display (the one source for every "⌃⌥" in the app)

    /// Compact glyphs: "⌃⌥", "Right ⌥", "fn".
    var symbols: String {
        if keys.count == 1, let k = keys.first {
            if k == .fn { return "fn" }
            return k.side.map { "\($0) \(k.glyph)" } ?? k.glyph
        }
        return keys.map { k in
            let g = k.glyph
            return k.side.map { "\($0.prefix(1))\(g)" } ?? g
        }.joined()
    }

    /// Words: "Control + Option", "Right Option", "Fn (🌐)".
    var name: String {
        keys.map { k in
            if k == .fn { return "Fn (🌐)" }
            return k.side.map { "\($0) \(k.word)" } ?? k.word
        }.joined(separator: " + ")
    }

    /// True for chords that are just Control and Option (any sides): the
    /// default Clicky also uses.
    var isControlOption: Bool {
        keys.count == 2 && keys.allSatisfy { $0.order <= 1 } && Set(keys.map(\.order)) == [0, 1]
    }

    var usesFn: Bool { keys.contains(.fn) }

    // MARK: Validation

    /// nil when the chord is fine for push-to-talk, else why not.
    var problem: String? {
        if keys.isEmpty { return "Hold at least one modifier key." }
        if keys.count == 1, let k = keys.first {
            switch k {
            case .rightOption, .rightCommand, .rightControl, .fn: return nil
            case .shift, .leftShift, .rightShift:
                return "⇧ alone fires every time you type a capital letter. Add another modifier."
            default:
                let side = k.side ?? "Either"
                return "\(side) \(k.glyph) alone fires while you type and use shortcuts. Use a right-side key or two modifiers."
            }
        }
        return nil
    }

    /// The chord a capture produced: one physical key stays exact
    /// ("Right ⌥"); two or more become either-side keys ("⌃⇧").
    static func captured(_ peak: PhysicalModifiers) -> PushToTalkShortcut {
        let members = peak.members
        if members.count == 1, let only = members.first { return .init([ChordKey.exact(only)]) }
        return .init(members.map(ChordKey.family(of:)))
    }

    // MARK: Storage

    var storageValue: String { keys.map(\.rawValue).joined(separator: "+") }

    init?(storageValue: String) {
        let keys = storageValue.split(separator: "+").compactMap { ChordKey(rawValue: String($0)) }
        guard !keys.isEmpty, keys.count == storageValue.split(separator: "+").count else { return nil }
        self.init(keys)
        if problem != nil { return nil }
    }
}

// MARK: - Settings

/// The chosen push-to-talk chord (UserDefaults `pushToTalk.shortcut`).
/// Changing it applies to the running event tap at once.
@MainActor
final class PushToTalkSettings: ObservableObject {
    static let shared = PushToTalkSettings()
    static let storageKey = "pushToTalk.shortcut"

    @Published var shortcut: PushToTalkShortcut {
        didSet {
            guard shortcut != oldValue else { return }
            UserDefaults.standard.set(shortcut.storageValue, forKey: Self.storageKey)
            HotkeyMonitor.shared.shortcut = shortcut
            Log.info("Push-to-talk shortcut → \(shortcut.name) (\(shortcut.storageValue))")
        }
    }

    private init() {
        shortcut = Self.stored
    }

    static var stored: PushToTalkShortcut {
        UserDefaults.standard.string(forKey: storageKey).flatMap(PushToTalkShortcut.init(storageValue:)) ?? .default
    }

    /// Records the next chord and keeps it if it's usable. `done` gets nil on
    /// success or cancel, else what to tell the user.
    func record(_ done: @escaping (String?) -> Void) {
        HotkeyMonitor.shared.startCapture { [weak self] result in
            switch result {
            case .success(let chord):
                if let problem = chord.problem {
                    Log.info("Recorded \(chord.storageValue) rejected: \(problem)")
                    done(problem)
                } else {
                    self?.shortcut = chord
                    done(nil)
                }
            case .failure(.notModifier):
                done("Modifier keys only (⌃ ⌥ ⇧ ⌘ fn). Letters and other keys don't work for push-to-talk.")
            case .failure(.timedOut):
                done("Nothing recorded. Click Record and hold your keys.")
            case .failure(.tapNotRunning):
                done("Push-to-talk isn't running yet (Accessibility).")
            case .failure(.cancelled):
                done(nil)
            }
        }
    }

    /// Shortcut for views that only need the text: "⌃⌥".
    static var symbols: String { shared.shortcut.symbols }
}

// MARK: - Known conflicts

enum ShortcutConflicts {
    /// HeyClicky ("Clicky") holds ⌃⌥ for its own push-to-talk.
    static var clickyInstalled: Bool {
        if NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.humansongs.clicky") != nil { return true }
        let fm = FileManager.default
        let dirs = ["/Applications", fm.homeDirectoryForCurrentUser.appendingPathComponent("Applications").path]
        return dirs.contains { dir in
            ["HeyClicky.app", "Clicky.app"].contains { fm.fileExists(atPath: "\(dir)/\($0)") }
        }
    }

    /// What the 🌐 key does on its own (System Settings → Keyboard):
    /// 0 nothing, 1 change input source, 2 emoji, 3 dictation. nil = unset
    /// (macOS then uses its default, which isn't "nothing").
    static var fnKeyAction: Int? {
        UserDefaults(suiteName: "com.apple.HIToolbox")?.object(forKey: "AppleFnUsageType") as? Int
    }

    /// Warnings for a chord, newest problems first. Empty = none known.
    static func warnings(for s: PushToTalkShortcut) -> [String] {
        var out: [String] = []
        if s.isControlOption && clickyInstalled {
            out.append("HeyClicky is installed and also uses ⌃⌥ to talk, so both apps start listening. Pick another chord here, or change Clicky's.")
        }
        if s.usesFn && fnKeyAction != 0 {
            out.append("macOS also acts on 🌐 (emoji, dictation or input source). Set System Settings → Keyboard → “Press 🌐 key to” Do Nothing.")
        }
        return out
    }
}
