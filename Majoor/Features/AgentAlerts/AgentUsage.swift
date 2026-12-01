import Foundation
import SwiftUI

/// 5-hour and weekly usage limits for Claude Code and Codex, from local,
/// documented sources only (no Keychain, no private endpoints):
///
/// - Claude Code: the `rate_limits` object in the JSON Claude Code pipes to
///   its statusline command (`five_hour` / `seven_day`, each with
///   `used_percentage` and `resets_at` epoch seconds). Opt-in: Majoor's
///   statusline forwards that JSON here and then runs your own statusline,
///   if you had one, so what you see in Claude doesn't change. Only Pro/Max
///   plans get these fields, and only after the session's first response.
/// - Codex: the latest `rate_limits` event in `~/.codex/sessions/**/rollout-*.jsonl`
///   (`primary` / `secondary` windows with `used_percent`, `window_minutes`,
///   `resets_at`). Read-only, nothing to install.
@MainActor
final class AgentUsageController: ObservableObject {
    static let shared = AgentUsageController()

    struct Window: Equatable, Codable {
        /// "5h", "Week", or "<n>h" for other windows.
        let label: String
        let usedPercent: Double
        let resetsAt: Date?
    }

    struct Usage: Equatable, Codable {
        var windows: [Window]
        var updated: Date
    }

    @Published private(set) var claude: Usage?
    @Published private(set) var codex: Usage?

    private static let claudeKey = "agentUsageClaude"
    private var timer: Timer?

    private init() {
        if let data = UserDefaults.standard.data(forKey: Self.claudeKey),
           let saved = try? JSONDecoder().decode(Usage.self, from: data) {
            claude = saved
        }
    }

    func start() {
        refreshCodex()
        timer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.refreshCodex() }
        }
    }

    // MARK: Claude (statusline JSON)

    func ingestClaudeStatusline(_ payload: [String: Any]) {
        guard let limits = payload["rate_limits"] as? [String: Any] else { return }
        var windows: [Window] = []
        for (key, label) in [("five_hour", "5h"), ("seven_day", "Week")] {
            guard let w = limits[key] as? [String: Any],
                  let used = (w["used_percentage"] as? NSNumber)?.doubleValue else { continue }
            let resets = (w["resets_at"] as? NSNumber).map { Date(timeIntervalSince1970: $0.doubleValue) }
            windows.append(Window(label: label, usedPercent: used, resetsAt: resets))
        }
        guard !windows.isEmpty else { return }
        let usage = Usage(windows: windows, updated: Date())
        if usage.windows != claude?.windows { claude = usage } else { claude?.updated = usage.updated }
        if let data = try? JSONEncoder().encode(usage) { UserDefaults.standard.set(data, forKey: Self.claudeKey) }
    }

    // MARK: Codex (session logs)

    func refreshCodex() {
        let root = AgentHookInstaller.home.appendingPathComponent(".codex/sessions", isDirectory: true)
        DispatchQueue.global(qos: .utility).async {
            let usage = Self.readCodex(root: root)
            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    if usage != self.codex { self.codex = usage }
                }
            }
        }
    }

    /// Newest rollout file → its last line with `rate_limits`.
    nonisolated static func readCodex(root: URL) -> Usage? {
        guard let file = newestRollout(in: root),
              let handle = try? FileHandle(forReadingFrom: file) else { return nil }
        defer { try? handle.close() }
        let size = (try? handle.seekToEnd()) ?? 0
        let chunk: UInt64 = 512 * 1024
        try? handle.seek(toOffset: size > chunk ? size - chunk : 0)
        guard let data = try? handle.readToEnd(), let text = String(data: data, encoding: .utf8) else { return nil }
        for line in text.split(separator: "\n").reversed() where line.contains("\"rate_limits\"") {
            guard let obj = try? JSONSerialization.jsonObject(with: Data(line.utf8)) as? [String: Any] else { continue }
            let payload = obj["payload"] as? [String: Any] ?? obj
            guard let limits = payload["rate_limits"] as? [String: Any] else { continue }
            let stamp = (obj["timestamp"] as? String).flatMap { ISO8601DateFormatter.withFractional.date(from: $0) } ?? Date()
            var windows: [Window] = []
            for key in ["primary", "secondary"] {
                guard let w = limits[key] as? [String: Any],
                      let used = (w["used_percent"] as? NSNumber)?.doubleValue else { continue }
                let minutes = (w["window_minutes"] as? NSNumber)?.intValue ?? 0
                var resets: Date?
                if let at = (w["resets_at"] as? NSNumber)?.doubleValue {
                    resets = Date(timeIntervalSince1970: at)
                } else if let inSec = (w["resets_in_seconds"] as? NSNumber)?.doubleValue {
                    resets = stamp.addingTimeInterval(inSec)
                }
                windows.append(Window(label: label(minutes: minutes), usedPercent: used, resetsAt: resets))
            }
            if windows.isEmpty { continue }
            // Shortest window first, like Claude's (5h, then Week).
            windows.sort { order($0.label) < order($1.label) }
            return Usage(windows: windows, updated: stamp)
        }
        return nil
    }

    nonisolated private static func label(minutes: Int) -> String {
        switch minutes {
        case 300: return "5h"
        case 10080: return "Week"
        case 0: return "Limit"
        default: return minutes % 1440 == 0 ? "\(minutes / 1440)d" : "\(max(1, minutes / 60))h"
        }
    }

    nonisolated private static func order(_ label: String) -> Int {
        switch label {
        case "5h": return 0
        case "Week": return 2
        default: return 1
        }
    }

    /// Sessions live in `YYYY/MM/DD/rollout-*.jsonl`; only the newest few
    /// day folders are looked at.
    nonisolated private static func newestRollout(in root: URL) -> URL? {
        let fm = FileManager.default
        func children(_ url: URL) -> [URL] {
            ((try? fm.contentsOfDirectory(at: url, includingPropertiesForKeys: nil)) ?? [])
                .sorted { $0.lastPathComponent > $1.lastPathComponent }
        }
        var days: [URL] = []
        outer: for year in children(root) {
            for month in children(year) {
                for day in children(month) {
                    days.append(day)
                    if days.count >= 3 { break outer }
                }
            }
        }
        var best: (URL, Date)?
        for day in days {
            for file in children(day) where file.pathExtension == "jsonl" {
                let date = (try? file.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast
                if best == nil || date > best!.1 { best = (file, date) }
            }
        }
        return best?.0
    }
}

extension ISO8601DateFormatter {
    static let withFractional: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
}

/// Compact usage meters for the Agents tab: one line per agent with data,
/// "5h ▮▮▯ 42% · 1h 10m" and "Week ▮▯▯ 12% · 3d 4h". Colours are status
/// colours (green / amber / red by how close you are), never the theme.
struct AgentUsageRow: View {
    @ObservedObject private var usage = AgentUsageController.shared
    @ObservedObject private var agents = AgentAlertsController.shared
    @State private var meterOn = AgentHookInstaller.usageMeterInstalled
    @State private var confirming = false

    var body: some View {
        let rows: [(String, AgentUsageController.Usage)] = [
            // Claude's numbers only update while the statusline meter is on.
            meterOn ? usage.claude.map { ("Claude", $0) } : nil, usage.codex.map { ("Codex", $0) },
        ].compactMap { $0 }
        VStack(alignment: .leading, spacing: 5) {
            ForEach(rows, id: \.0) { name, u in line(name, u) }
            if !meterOn && agents.isAvailable(.claude) {
                Button {
                    if confirming {
                        confirming = false
                        do {
                            try AgentHookInstaller.installUsageMeter()
                            meterOn = true
                        } catch {
                            agents.lastError = "Usage meter: \(error.localizedDescription)"
                        }
                    } else {
                        withAnimation(.easeInOut(duration: 0.15)) { confirming = true }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            withAnimation(.easeInOut(duration: 0.15)) { confirming = false }
                        }
                    }
                } label: {
                    Label(confirming ? "Click again to add to ~/.claude/settings.json" : "Show Claude Code usage limits",
                          systemImage: "gauge.with.needle")
                        .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.55))
                }
                .buttonStyle(.plain)
                .help("Claude Code sends its 5-hour and weekly limits to its statusline. Majoor sets a statusline "
                      + "that passes them on and then runs your own statusline unchanged. Remove it with Disconnect.")
            }
        }
        .onAppear {
            meterOn = AgentHookInstaller.usageMeterInstalled
            usage.refreshCodex()
        }
    }

    private func line(_ name: String, _ u: AgentUsageController.Usage) -> some View {
        HStack(spacing: 10) {
            Text(name)
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.7))
                .frame(width: 44, alignment: .leading)
            ForEach(u.windows, id: \.label) { w in meter(w) }
            Spacer(minLength: 0)
        }
        .help("Updated \(u.updated.formatted(.relative(presentation: .named)))")
    }

    private func meter(_ w: AgentUsageController.Window) -> some View {
        let fraction = min(1, max(0, w.usedPercent / 100))
        let tint = w.usedPercent >= 90 ? agentDenyColor : w.usedPercent >= 70 ? agentAskColor : agentAllowColor
        return HStack(spacing: 5) {
            Text(w.label)
                .font(.system(size: 10, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.5))
            ZStack(alignment: .leading) {
                Capsule().fill(Color.white.opacity(0.1))
                Capsule().fill(tint).frame(width: 46 * fraction)
            }
            .frame(width: 46, height: 5)
            Text("\(Int(w.usedPercent.rounded()))%")
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.85))
                .monospacedDigit()
            if let reset = w.resetsAt {
                TimelineView(.periodic(from: .now, by: 30)) { ctx in
                    Text(Self.countdown(to: reset, now: ctx.date))
                        .font(.system(size: 10, design: .rounded))
                        .foregroundStyle(.white.opacity(0.4))
                        .monospacedDigit()
                }
                .help("Resets \(reset.formatted(date: .abbreviated, time: .shortened))")
            }
        }
    }

    /// "resets in 1h 10m", "3d 4h", or "reset" once past.
    static func countdown(to date: Date, now: Date) -> String {
        let s = Int(date.timeIntervalSince(now))
        guard s > 0 else { return "reset" }
        let d = s / 86400, h = (s % 86400) / 3600, m = (s % 3600) / 60
        if d > 0 { return "\(d)d \(h)h" }
        if h > 0 { return "\(h)h \(m)m" }
        return "\(max(1, m))m"
    }
}
