import AppKit

/// Voice tools that work on text in the user's current app, or answer from
/// the web:
/// - `edit_selection(instruction)`: rewrite the selected text in place.
/// - `read_selection()`: hand the selected text to the model so it can
///   summarize / explain / translate it out loud.
/// - `web_answer(question)`: a short spoken answer from a live web search.
enum TextTools {
    static let names: Set<String> = ["edit_selection", "read_selection", "web_answer"]

    /// Longest selection sent to the model. Bigger ones are refused for
    /// editing (a partial rewrite would lose text) and cut for reading.
    static let maxEditChars = 12_000
    static let maxReadChars = 6_000

    static func execute(_ call: ToolCall) async -> ToolResult {
        guard let key = Config.openAIKey else {
            return ToolResult(ok: false, summary: "No OpenAI key, so this can't run.")
        }
        let client = OpenAIClient(apiKey: key)
        switch call.name {
        case "edit_selection":
            let instruction = (call.arguments["instruction"] as? String ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !instruction.isEmpty else {
                return ToolResult(ok: false, summary: "edit_selection missing instruction")
            }
            return await editSelection(instruction: instruction, client: client)
        case "read_selection":
            return await readSelection()
        case "web_answer":
            let question = (call.arguments["question"] as? String ?? "")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard !question.isEmpty else {
                return ToolResult(ok: false, summary: "web_answer missing question")
            }
            return await webAnswer(question, client: client)
        default:
            return ToolResult(ok: false, summary: "Unknown tool: \(call.name)")
        }
    }

    // MARK: - Selection

    private static func editSelection(instruction: String, client: OpenAIClient) async -> ToolResult {
        let (app, secure) = await MainActor.run { () -> (String, Bool) in
            let f = TextControl.focus()
            return (f.appName ?? "the app", f.isSecure)
        }
        if secure { return ToolResult(ok: false, summary: "The focus is a password field; nothing was changed.") }
        guard let text = await TextControl.selectedText() else {
            return ToolResult(ok: false, summary: "No text is selected in \(app). Nothing was changed. Ask the user to select the text first.")
        }
        guard text.count <= maxEditChars else {
            return ToolResult(ok: false, summary: "The selection is too long to rewrite (\(text.count) characters). Nothing was changed.")
        }
        let rewritten: String
        do {
            rewritten = try await client.rewrite(text, instruction: instruction)
        } catch {
            Log.error("edit_selection failed: \(error.localizedDescription)")
            return ToolResult(ok: false, summary: "The rewrite failed. Nothing was changed.")
        }
        guard !rewritten.isEmpty else {
            return ToolResult(ok: false, summary: "The rewrite came back empty. Nothing was changed.")
        }
        switch await TextControl.insert(rewritten) {
        case .inserted:
            return ToolResult(ok: true, summary: "Replaced the selected text in \(app) (\(words(text)) → \(words(rewritten)) words). Confirm in a few words; do not read the text out.")
        case .pastedUnconfirmed:
            return ToolResult(ok: true, summary: "Pasted the rewritten text in \(app), but couldn't confirm the field is editable. It is also on the clipboard. Do not read the text out.")
        case .refusedSecure:
            return ToolResult(ok: false, summary: "The focus is a password field; nothing was changed.")
        }
    }

    private static func readSelection() async -> ToolResult {
        let app = await MainActor.run { TextControl.focus().appName ?? "the app" }
        guard var text = await TextControl.selectedText() else {
            return ToolResult(ok: false, summary: "No text is selected in \(app). Ask the user to select the text first.")
        }
        var note = ""
        if text.count > maxReadChars {
            text = String(text.prefix(maxReadChars))
            note = " (only the first \(maxReadChars) characters)"
        }
        return ToolResult(ok: true, summary: """
        Selected text in \(app)\(note):
        \"\"\"
        \(text)
        \"\"\"
        Do what the user asked with it in at most three short spoken sentences. Don't read it out unless asked.
        """)
    }

    // MARK: - Web

    private static func webAnswer(_ question: String, client: OpenAIClient) async -> ToolResult {
        do {
            let r = try await client.webAnswer(question)
            let sources = r.sources.isEmpty ? "" : " Sources: \(r.sources.joined(separator: ", "))."
            return ToolResult(ok: true, summary: "Web answer: \(r.answer)\(sources) Say the answer in one to three short sentences; don't read out the sources.")
        } catch {
            Log.error("web_answer failed: \(error.localizedDescription)")
            return ToolResult(ok: false, summary: "The web search failed. Offer to open a Google search instead.")
        }
    }

    private static func words(_ s: String) -> Int {
        s.split(whereSeparator: { $0.isWhitespace || $0.isNewline }).count
    }
}
