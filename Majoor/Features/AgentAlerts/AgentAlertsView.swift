import SwiftUI

/// Status colours for agents. Like recording red and timer green, they never
/// follow the theme.
private let agentDoneColor = Color(red: 0.35, green: 0.85, blue: 0.55)
private let agentAttentionColor = Color(red: 1.0, green: 0.72, blue: 0.25)
private let agentWorkingColor = Color(red: 0.45, green: 0.7, blue: 1.0)

private typealias Agents = AgentAlertsController

private func color(for state: Agents.State) -> Color {
    switch state {
    case .needsYou: return agentAttentionColor
    case .done: return agentDoneColor
    case .working: return agentWorkingColor
    case .idle: return Color.white.opacity(0.3)
    }
}

private func label(for s: Agents.Session) -> String {
    switch s.state {
    case .needsYou(.permission): return "Needs you"
    case .needsYou(.question): return "Has a question"
    case .needsYou(.attention): return "Needs you"
    case .done: return "Done"
    case .working: return "Working"
    case .idle: return "Idle"
    }
}

// MARK: - Collapsed wing

/// Right-wing badge: newest alert's agent + "Done" / "Needs you", with a
/// count when several sessions are waiting. Bounces when one newly needs you.
struct AgentAlertCompactView: View {
    @ObservedObject private var controller = Agents.shared
    @State private var pulse = false
    @State private var hop: CGFloat = 0

    var body: some View {
        let alerts = controller.alerts
        if let alert = alerts.first {
            HStack(spacing: 5) {
                Image(systemName: alert.source.symbol)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(color(for: alert.state))
                    .scaleEffect(pulse ? 1.15 : 0.9)
                Text(alert.needsYou ? "Needs you" : "Done")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                if alerts.count > 1 {
                    Text("\(alerts.count)")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .padding(.horizontal, 4)
                        .background(Capsule().fill(color(for: alert.state)))
                }
            }
            .frame(height: 22)
            .offset(y: hop)
            .help("\(alert.source.name) · \(alert.project ?? "") · \(alert.detail.isEmpty ? label(for: alert) : alert.detail)")
            .onAppear {
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) { pulse = true }
            }
            .onChange(of: controller.bounce) { _, _ in
                withAnimation(.spring(response: 0.18, dampingFraction: 0.4)) { hop = 3 }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.45)) { hop = 0 }
                }
            }
        }
    }
}

// MARK: - Home card

/// Home card under the next meeting (fills the space beside Keep Awake):
/// a header that opens the Agents tab, then the sessions that matter most
/// right now: needs you first, then working, then just done.
struct AgentsHomeCard: View {
    @ObservedObject private var controller = Agents.shared
    @ObservedObject private var notch = NotchState.shared

    private let maxRows = 3

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) { notch.tab = .agents }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: NotchState.Tab.agents.symbol)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.7))
                    Text("Agents")
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    Spacer(minLength: 4)
                    Text(headerCount)
                        .font(.system(size: 10.5, weight: .medium, design: .rounded))
                        .foregroundStyle(Color.white.opacity(0.45))
                        .lineLimit(1)
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color.white.opacity(0.45))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Open the Agents tab")

            if rows.isEmpty {
                Text(emptyText)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.45))
                    .lineLimit(2)
            } else {
                VStack(alignment: .leading, spacing: 5) {
                    ForEach(rows) { row($0) }
                    if active.count > maxRows {
                        Text("+\(active.count - maxRows) more in Agents")
                            .font(.system(size: 10, weight: .medium, design: .rounded))
                            .foregroundStyle(Color.white.opacity(0.4))
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .onAppear { controller.refreshConnections() }
    }

    /// Everything but idle sessions, most urgent first.
    private var active: [Agents.Session] {
        func rank(_ s: Agents.Session) -> Int {
            switch s.state {
            case .needsYou: return 0
            case .working: return 1
            case .done: return 2
            case .idle: return 3
            }
        }
        return controller.sessions.filter { $0.state != .idle }
            .sorted { rank($0) != rank($1) ? rank($0) < rank($1) : $0.stateSince > $1.stateSince }
    }

    private var rows: [Agents.Session] { Array(active.prefix(maxRows)) }

    private var headerCount: String {
        let n = controller.needsYouCount, w = controller.workingCount
        if n > 0 { return "\(n) need\(n == 1 ? "s" : "") you" }
        if w > 0 { return "\(w) working" }
        return ""
    }

    private var emptyText: String {
        controller.connected.values.contains(true)
            ? "Nothing running. Sessions show up here while they work."
            : "Connect Claude Code or Codex in the Agents tab."
    }

    private func row(_ s: Agents.Session) -> some View {
        HStack(spacing: 6) {
            Circle().fill(color(for: s.state)).frame(width: 6, height: 6)
            Text(s.project ?? s.source.shortName)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
                .fixedSize()
            Text(rowDetail(s))
                .font(.system(size: 11, design: .rounded))
                .foregroundStyle(s.needsYou ? agentAttentionColor : Color.white.opacity(0.55))
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 2)
            if controller.canOpen(s) {
                Button { controller.open(s) } label: {
                    Image(systemName: "arrow.up.forward.app")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color.white.opacity(0.75))
                        .frame(width: 18, height: 18)
                        .background(Circle().fill(Color.white.opacity(0.08)))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .help("Open")
            }
        }
    }

    private func rowDetail(_ s: Agents.Session) -> String {
        let status = label(for: s)
        guard !s.detail.isEmpty else { return status }
        return s.state == .working ? status : "\(status) · \(s.detail)"
    }
}

// MARK: - Agents tab

/// The Agents tab: every live Claude Code / Codex session grouped by project,
/// with Open / Allow / Deny, plus the Connect chips and settings.
struct AgentsTabView: View {
    @ObservedObject private var controller = Agents.shared
    @AppStorage(NotchTheme.storageKey) private var theme: NotchTheme = .default
    @State private var confirmDisconnect: Agents.Source?
    @State private var confirmAnswer = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            header
            if let error = controller.lastError {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 10.5, weight: .medium, design: .rounded))
                    .foregroundStyle(agentAttentionColor)
                    .lineLimit(2)
            }
            list
            settingsRow
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.06)))
        .onAppear { controller.refreshConnections() }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 8) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Agents")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 10.5, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            ForEach(Agents.Source.allCases, id: \.self) { connectChip($0) }
        }
    }

    private var subtitle: String {
        let n = controller.needsYouCount, w = controller.workingCount
        var parts: [String] = []
        if n > 0 { parts.append("\(n) need\(n == 1 ? "s" : "") you") }
        if w > 0 { parts.append("\(w) working") }
        if parts.isEmpty {
            return controller.sessions.isEmpty ? "Sessions show up here while they run." : "All quiet."
        }
        return parts.joined(separator: " · ")
    }

    // MARK: List

    /// Projects in order of their most recent activity.
    private var groups: [(project: String, sessions: [Agents.Session])] {
        var order: [String] = []
        var map: [String: [Agents.Session]] = [:]
        for s in controller.sessions {
            let key = s.project ?? "Other"
            if map[key] == nil { order.append(key) }
            map[key, default: []].append(s)
        }
        return order.map { ($0, map[$0]!) }
    }

    @ViewBuilder
    private var list: some View {
        if controller.sessions.isEmpty {
            VStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.3))
                Text(emptyText)
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.5))
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
        } else {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(groups, id: \.project) { group in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(group.project.uppercased())
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .tracking(0.6)
                                .foregroundStyle(Color.white.opacity(0.4))
                                .lineLimit(1)
                            ForEach(group.sessions) { sessionRow($0) }
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxHeight: 210)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var emptyText: String {
        controller.connected.values.contains(true)
            ? "No sessions yet. Start one in Claude Code or Codex\nand it shows up here: working, needs you, done."
            : "Connect Claude Code or Codex (top right) to see\nwhen an agent is working, done, or needs you."
    }

    private func sessionRow(_ s: Agents.Session) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 7) {
                statusDot(s.state)
                Image(systemName: s.source.symbol)
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.6))
                Text(label(for: s))
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(s.needsYou ? agentAttentionColor : .white)
                    .lineLimit(1)
                    .fixedSize()
                Text(detailText(s))
                    .font(.system(size: 11, design: .rounded))
                    .foregroundStyle(Color.white.opacity(s.state == .idle ? 0.4 : 0.65))
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: 4)
                ForEach(meta(s), id: \.self) { chip($0) }
                Text(s.stateSince, style: .relative)
                    .font(.system(size: 10, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.35))
                    .lineLimit(1)
                    .fixedSize()
                if controller.canOpen(s) {
                    smallButton("arrow.up.forward.app", help: openHelp(s)) { controller.open(s) }
                }
                smallButton("xmark", help: s.isAlert ? "Dismiss" : "Remove from the list") {
                    if s.isAlert { controller.dismiss(s) } else { controller.forget(s) }
                }
            }
            if let pending = s.pending {
                answerRow(s, pending: pending)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(s.needsYou ? agentAttentionColor.opacity(0.1) : Color.white.opacity(0.04))
        )
    }

    private func detailText(_ s: Agents.Session) -> String {
        if !s.detail.isEmpty { return s.detail }
        if s.state == .working, let tool = s.lastTool { return "Last: \(tool)" }
        return s.source.name
    }

    /// Small chips: permission mode when it isn't the default, and effort.
    private func meta(_ s: Agents.Session) -> [String] {
        var out: [String] = []
        switch s.permissionMode {
        case "plan": out.append("plan")
        case "acceptEdits": out.append("auto-edit")
        case "auto": out.append("auto")
        case "dontAsk": out.append("don't ask")
        case "bypassPermissions": out.append("bypass")
        default: break
        }
        if let e = s.effort, e != "medium" { out.append(e) }
        return out
    }

    private func openHelp(_ s: Agents.Session) -> String {
        if s.appBundleID == Agents.claudeAppID, s.hostSessionID.map(Agents.isHostSessionID) == true {
            return "Open this session in Claude"
        }
        return "Open the app it's running in"
    }

    private func answerRow(_ s: Agents.Session, pending: Agents.PendingRequest) -> some View {
        HStack(spacing: 6) {
            Image(systemName: "hand.raised.fill")
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(agentAttentionColor)
            TimelineView(.periodic(from: .now, by: 1)) { ctx in
                let left = max(0, Int(pending.expires.timeIntervalSince(ctx.date).rounded()))
                Text(left > 0 ? "Answer here within \(left)s, or in \(s.source.shortName) after" : "Answer in \(s.source.shortName)")
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .foregroundStyle(Color.white.opacity(0.55))
                    .monospacedDigit()
            }
            Spacer(minLength: 4)
            answerButton("Deny", fill: Color.white.opacity(0.1), text: .white) { controller.answer(s, allow: false) }
            answerButton("Allow once", fill: theme.accent, text: theme.onAccent) { controller.answer(s, allow: true) }
        }
        .padding(.leading, 13)
    }

    private func answerButton(_ title: String, fill: Color, text: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                .padding(.horizontal, 9)
                .padding(.vertical, 3)
                .foregroundStyle(text)
                .background(Capsule().fill(fill))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func statusDot(_ state: Agents.State) -> some View {
        Circle()
            .fill(color(for: state))
            .frame(width: 7, height: 7)
            .overlay {
                if state == .working {
                    Circle().stroke(agentWorkingColor.opacity(0.5), lineWidth: 1).scaleEffect(1.8)
                        .phaseAnimator([0.4, 1.0]) { view, phase in view.opacity(phase) }
                }
            }
    }

    private func chip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9, weight: .semibold, design: .rounded))
            .foregroundStyle(Color.white.opacity(0.6))
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(Capsule().fill(Color.white.opacity(0.08)))
            .lineLimit(1)
            .fixedSize()
    }

    private func smallButton(_ symbol: String, help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.white.opacity(0.75))
                .frame(width: 18, height: 18)
                .background(Circle().fill(Color.white.opacity(0.08)))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    // MARK: Settings

    private var settingsRow: some View {
        HStack(spacing: 8) {
            toggleChip("Sound", symbol: controller.soundOn ? "speaker.wave.2.fill" : "speaker.slash.fill",
                       isOn: controller.soundOn,
                       help: "Play a sound when an agent needs you or finishes") {
                controller.soundOn.toggle()
            }
            toggleChip(confirmAnswer ? "Turn on? Click again" : "Answer prompts from the notch",
                       symbol: "hand.raised", isOn: controller.answerFromNotch,
                       help: answerHelp) {
                if controller.answerFromNotch {
                    controller.answerFromNotch = false
                } else if confirmAnswer {
                    confirmAnswer = false
                    controller.answerFromNotch = true
                } else {
                    withAnimation(.easeInOut(duration: 0.15)) { confirmAnswer = true }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                        withAnimation(.easeInOut(duration: 0.15)) { confirmAnswer = false }
                    }
                }
            }
            Spacer(minLength: 0)
        }
    }

    private var answerHelp: String {
        "Claude Code only. Shows Allow once / Deny on permission prompts. "
            + "While it's on, Claude waits up to \(AgentHookInstaller.answerWait)s for your answer here "
            + "before showing its own prompt."
    }

    private func toggleChip(_ title: String, symbol: String, isOn: Bool, help: String,
                            action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 4) {
                Image(systemName: isOn ? "checkmark.circle.fill" : symbol)
                    .font(.system(size: 10, weight: .semibold))
                Text(title)
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(isOn ? theme.onAccent : Color.white.opacity(0.75))
            .background(Capsule().fill(isOn ? theme.accent : Color.white.opacity(0.08)))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .help(help)
    }

    // MARK: Connect

    @ViewBuilder
    private func connectChip(_ source: Agents.Source) -> some View {
        let isOn = controller.connected[source] == true
        let available = controller.isAvailable(source)
        let confirming = confirmDisconnect == source
        let file = AgentHookInstaller.configURL(source).path
            .replacingOccurrences(of: FileManager.default.homeDirectoryForCurrentUser.path, with: "~")

        // Both connecting and disconnecting edit the agent's config file, so
        // each takes a second click within 3 s.
        Button {
            if confirming {
                confirmDisconnect = nil
                controller.toggle(source)
            } else {
                withAnimation(.easeInOut(duration: 0.15)) { confirmDisconnect = source }
                DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        if confirmDisconnect == source { confirmDisconnect = nil }
                    }
                }
            }
        } label: {
            HStack(spacing: 4) {
                Image(systemName: isOn ? "checkmark.circle.fill" : source.symbol)
                    .font(.system(size: 10, weight: .semibold))
                Text(confirming ? (isOn ? "Disconnect?" : "Connect \(source.shortName)?") : source.name)
                    .font(.system(size: 10.5, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .fixedSize()
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .foregroundStyle(confirming ? (isOn ? Color.white : theme.onAccent)
                                        : (isOn ? theme.onAccent : Color.white.opacity(0.75)))
            .background(Capsule().fill(
                confirming ? (isOn ? Color.red.opacity(0.75) : theme.accent)
                           : (isOn ? theme.accent : Color.white.opacity(0.08))
            ))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!available && !isOn)
        .opacity(!available && !isOn ? 0.4 : 1)
        .help(chipHelp(source, isOn: isOn, available: available, confirming: confirming, file: file))
    }

    private func chipHelp(_ s: Agents.Source, isOn: Bool, available: Bool,
                          confirming: Bool, file: String) -> String {
        if confirming {
            return isOn ? "Click again to remove Majoor's hooks from \(file)"
                        : "Click again to add Majoor's hooks to \(file)"
        }
        if isOn { return "\(s.name) is connected. Click to disconnect." }
        if !available { return "\(s.name) isn't installed on this Mac." }
        return "Connect \(s.name): adds Majoor's hooks to \(file) (a backup is saved next to it). Applies to new sessions."
    }
}
