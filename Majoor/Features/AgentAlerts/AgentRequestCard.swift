import SwiftUI

/// Status colours for approvals. Like the other agent colours they never
/// follow the theme: Allow is always green, Deny always red.
let agentAllowColor = Color(red: 0.30, green: 0.82, blue: 0.50)
let agentDenyColor = Color(red: 1.0, green: 0.42, blue: 0.40)
let agentAskColor = Color(red: 1.0, green: 0.72, blue: 0.25)

private typealias Agents = AgentAlertsController

/// One answerable request: a permission prompt (Allow / Always allow / Deny
/// with an optional reason) or an AskUserQuestion (pick options or type an
/// answer). Used by the drop-down under the collapsed notch and inline in
/// the Agents tab.
struct AgentRequestCard: View {
    enum Style { case banner, inline }

    let request: AgentAlertsController.Request
    var style: Style = .banner

    @ObservedObject private var controller = Agents.shared
    @State private var showReason = false
    @State private var reason = ""
    /// Question flow: which question, picked labels per question, typed text.
    @State private var step = 0
    @State private var picked: [Int: Set<String>] = [:]
    @State private var typed = ""
    @State private var answers: [String: String] = [:]
    @FocusState private var fieldFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: style == .banner ? 9 : 7) {
            header
            switch request.kind {
            case .permission: permission
            case .question: question
            }
        }
        .padding(style == .banner ? 0 : 9)
        .background {
            if style == .inline {
                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(Color.white.opacity(0.05))
            }
        }
    }

    // MARK: Header

    private var header: some View {
        HStack(spacing: 7) {
            Image(systemName: request.kind == .question ? "questionmark.bubble.fill" : "hand.raised.fill")
                .font(.system(size: style == .banner ? 13 : 11, weight: .semibold))
                .foregroundStyle(agentAskColor)
            VStack(alignment: .leading, spacing: 1) {
                Text(caption)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(1)
                Text(request.kind == .question ? currentQuestion?.question ?? request.title : request.title)
                    .font(.system(size: style == .banner ? 13 : 12, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 4)
            if let deadline = request.deadline {
                TimelineView(.periodic(from: .now, by: 1)) { ctx in
                    let left = max(0, Int(deadline.timeIntervalSince(ctx.date).rounded()))
                    chip(left > 0 ? "\(left)s" : "timed out")
                }
                .help("A claude -p run: nobody else can answer it, so it's denied if you don't answer in time.")
            }
            if let stats = request.diffStats { chip(stats) }
            if style == .banner {
                Button { controller.quiet(request.id) } label: {
                    Image(systemName: "chevron.up")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white.opacity(0.5))
                        .frame(width: 20, height: 20)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("Hide (still in the Agents tab, and in \(request.source.shortName))")
            }
        }
    }

    private var caption: String {
        var parts = [request.source.shortName, request.project].compactMap { $0 }
        if request.kind == .question {
            parts.append(request.questions.count > 1 ? "Question \(step + 1) of \(request.questions.count)" : "asks")
        } else {
            parts.append(request.tool)
        }
        if controller.requests.count > 1, style == .banner { parts.append("+\(controller.requests.count - 1) more") }
        return parts.joined(separator: " · ")
    }

    // MARK: Permission

    private var permission: some View {
        VStack(alignment: .leading, spacing: 8) {
            if !request.body.isEmpty {
                ScrollView(.vertical, showsIndicators: false) {
                    Text(attributedBody)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.85))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxHeight: style == .banner ? 110 : 80)
                .fixedSize(horizontal: false, vertical: true)
                .padding(8)
                .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white.opacity(0.07)))
            }
            if showReason {
                TextField("Tell Claude why, or what to do instead (optional)", text: $reason)
                    .textFieldStyle(.plain)
                    .font(.system(size: 11.5, design: .rounded))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white.opacity(0.08)))
                    .focused($fieldFocused)
                    .onSubmit { controller.deny(request.id, reason: reason) }
                    .onExitCommand { controller.deny(request.id, reason: reason) }
            }
            HStack(spacing: 6) {
                bigButton("Deny", hint: "esc", fill: agentDenyColor.opacity(0.22),
                          text: agentDenyColor) {
                    controller.deny(request.id, reason: showReason ? reason : nil)
                }
                if !showReason {
                    smallTextButton("Reason…") {
                        showReason = true
                        DispatchQueue.main.async { fieldFocused = true }
                    }
                    .help("Deny and tell Claude why")
                }
                Spacer(minLength: 4)
                if let always = request.alwaysLabel {
                    bigButton("Always allow", hint: nil, fill: Color.white.opacity(0.1), text: .white) {
                        controller.allow(request.id, always: true)
                    }
                    .help("Allow, and don't ask again for \(always)")
                }
                bigButton("Allow", hint: "⏎", fill: agentAllowColor, text: .black) {
                    controller.allow(request.id)
                }
            }
        }
    }

    /// Diff lines tinted: "+ " green, "- " red.
    private var attributedBody: AttributedString {
        guard request.diffStats != nil, request.tool != "Write" else { return AttributedString(request.body) }
        var out = AttributedString()
        for (i, line) in request.body.split(separator: "\n", omittingEmptySubsequences: false).enumerated() {
            var part = AttributedString((i > 0 ? "\n" : "") + line)
            if line.hasPrefix("+ ") { part.foregroundColor = agentAllowColor }
            else if line.hasPrefix("- ") { part.foregroundColor = agentDenyColor }
            out += part
        }
        return out
    }

    // MARK: Question

    private var currentQuestion: Agents.Request.Question? {
        request.questions.indices.contains(step) ? request.questions[step] : nil
    }

    @ViewBuilder
    private var question: some View {
        if let q = currentQuestion {
            VStack(alignment: .leading, spacing: 5) {
                ForEach(q.options, id: \.self) { option in
                    optionRow(option, q: q)
                }
                HStack(spacing: 6) {
                    TextField(q.options.isEmpty ? "Type your answer" : "Or type your own answer", text: $typed)
                        .textFieldStyle(.plain)
                        .font(.system(size: 11.5, design: .rounded))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 8, style: .continuous).fill(Color.white.opacity(0.08)))
                        .focused($fieldFocused)
                        .onSubmit { submitStep(q) }
                    if q.multiSelect || !typed.isEmpty {
                        bigButton(isLastStep ? "Send" : "Next", hint: "⏎", fill: agentAllowColor, text: .black) {
                            submitStep(q)
                        }
                        .disabled(selection(for: q).isEmpty && typed.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }
                HStack(spacing: 6) {
                    smallTextButton("Skip") { controller.deny(request.id) }
                        .help("Dismiss the question (Claude carries on without an answer)")
                    Spacer()
                    smallTextButton("Answer in \(request.source.shortName)") { controller.answerInAgent(request.id) }
                }
            }
        }
    }

    private func optionRow(_ option: Agents.Request.Question.Option, q: Agents.Request.Question) -> some View {
        let isOn = picked[step]?.contains(option.label) == true
        return Button {
            if q.multiSelect {
                var set = picked[step] ?? []
                if set.contains(option.label) { set.remove(option.label) } else { set.insert(option.label) }
                picked[step] = set
            } else {
                picked[step] = [option.label]
                submitStep(q)
            }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                if q.multiSelect {
                    Image(systemName: isOn ? "checkmark.square.fill" : "square")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(isOn ? agentAllowColor : .white.opacity(0.5))
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(option.label)
                        .font(.system(size: 12, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                    if !option.description.isEmpty {
                        Text(option.description)
                            .font(.system(size: 10.5, design: .rounded))
                            .foregroundStyle(.white.opacity(0.55))
                            .lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 9)
            .padding(.vertical, 6)
            .background(RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isOn ? agentAllowColor.opacity(0.18) : Color.white.opacity(0.07)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var isLastStep: Bool { step >= request.questions.count - 1 }

    private func selection(for q: Agents.Request.Question) -> [String] {
        // Keep the options' own order for multi-select answers.
        let set = picked[step] ?? []
        return q.options.map(\.label).filter(set.contains)
    }

    /// Typed text wins over picked options; multi-select joins with ", ".
    private func submitStep(_ q: Agents.Request.Question) {
        let text = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        let value = text.isEmpty ? selection(for: q).joined(separator: ", ") : text
        guard !value.isEmpty else { return }
        answers[q.question] = value
        typed = ""
        if isLastStep {
            controller.answer(request.id, answers: answers)
        } else {
            step += 1
        }
    }

    // MARK: Pieces

    private func bigButton(_ title: String, hint: String?, fill: Color, text: Color,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Text(title)
                    .font(.system(size: style == .banner ? 12 : 11, weight: .semibold, design: .rounded))
                if let hint, style == .banner {
                    Text(hint)
                        .font(.system(size: 9.5, weight: .medium, design: .rounded))
                        .opacity(0.6)
                }
            }
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, style == .banner ? 13 : 10)
            .padding(.vertical, style == .banner ? 6 : 4)
            .foregroundStyle(text)
            .background(Capsule().fill(fill))
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    private func smallTextButton(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 10.5, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
                .underline(false)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func chip(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 9.5, weight: .semibold, design: .monospaced))
            .foregroundStyle(.white.opacity(0.7))
            .padding(.horizontal, 5)
            .padding(.vertical, 1)
            .background(Capsule().fill(Color.white.opacity(0.1)))
            .fixedSize()
    }
}

/// Drop-down under the collapsed notch (and on top of the expanded panel
/// outside the Agents tab) for the oldest request you haven't hidden.
struct AgentRequestBanner: View {
    @ObservedObject private var controller = Agents.shared
    static let width: CGFloat = 440

    var body: some View {
        if let r = controller.bannerRequest {
            AgentRequestCard(request: r, style: .banner)
                .id(r.id)
                .padding(.horizontal, 14)
                .frame(width: Self.width)
        }
    }
}

/// One line on top of the expanded panel (any tab but Agents): what's
/// waiting, with Allow / Deny for a permission, or Answer (opens the Agents
/// tab) for a question. Kept to one line so the panel never outgrows the notch box.
struct AgentRequestStrip: View {
    @ObservedObject private var controller = AgentAlertsController.shared

    var body: some View {
        if let r = controller.bannerRequest {
            HStack(spacing: 8) {
                Image(systemName: r.kind == .question ? "questionmark.bubble.fill" : "hand.raised.fill")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(agentAskColor)
                Text(r.project.map { "\($0) · " } ?? "")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(.white.opacity(0.6))
                    + Text(r.kind == .question ? r.title : "\(r.tool): \(r.body.isEmpty ? r.title : AgentAlertsController.firstLine(r.body, limit: 80))")
                    .font(.system(size: 11, weight: .medium, design: .rounded))
                    .foregroundStyle(.white)
                Spacer(minLength: 6)
                if controller.requests.count > 1 {
                    Text("+\(controller.requests.count - 1)")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                }
                if r.kind == .permission {
                    pill("Deny", fill: agentDenyColor.opacity(0.22), text: agentDenyColor) { controller.deny(r.id) }
                    pill("Allow", fill: agentAllowColor, text: .black) { controller.allow(r.id) }
                } else {
                    pill("Answer", fill: agentAskColor, text: .black) {
                        withAnimation(.easeInOut(duration: 0.18)) { NotchState.shared.tab = .agents }
                    }
                }
            }
            .lineLimit(1)
            .padding(.horizontal, 10)
            .padding(.vertical, 7)
            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(agentAskColor.opacity(0.12)))
        }
    }

    private func pill(_ title: String, fill: Color, text: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .padding(.horizontal, 10)
                .padding(.vertical, 3)
                .foregroundStyle(text)
                .background(Capsule().fill(fill))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .fixedSize()
    }
}
