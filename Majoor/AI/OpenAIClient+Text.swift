import Foundation

/// One-shot text calls used by the voice tools: rewrite a selection, answer a
/// question from the live web. Same key and models as the rest of Majoor.
extension OpenAIClient {

    /// Rewrite `text` following a spoken instruction ("make it formal",
    /// "fix the grammar", "translate to Hindi"). Returns only the new text.
    func rewrite(_ text: String, instruction: String, model: String = "gpt-4o-mini") async throws -> String {
        let system = """
        You edit text for the user. Apply the instruction to the text and return ONLY the \
        resulting text: no preamble, no quotes around it, no explanation, no markdown fences. \
        Keep the original language, formatting, line breaks and tone unless the instruction \
        asks to change them. Never change names, brands, product names, code, URLs or \
        words you don't recognise (they are usually names) unless the instruction is about them. \
        If the instruction is to continue or expand, return the full \
        text including the original.
        """
        let raw = try await postChatCompletion(body: [
            "model": model,
            "temperature": 0.2,
            "messages": [
                ["role": "system", "content": system],
                ["role": "user", "content": "Instruction: \(instruction)\n\nNames to keep as written (any capitalisation): \(Self.vocabularyHint)\n\nText:\n\(text)"],
            ],
        ])
        guard let choices = raw["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw BrainError.malformedResponse("rewrite: no content")
        }
        return Self.stripFences(content)
    }

    struct WebAnswer {
        let answer: String
        /// Host names of cited pages, in order, without duplicates.
        let sources: [String]
    }

    /// Answer a question with OpenAI's built-in web search (Responses API).
    /// The answer is cut down to a short, speakable form.
    func webAnswer(_ question: String, model: String = "gpt-4o-mini") async throws -> WebAnswer {
        let now = ISO8601DateFormatter().string(from: Date())
        let raw = try await postJSON(path: "responses", body: [
            "model": model,
            "tools": [["type": "web_search", "search_context_size": "low"]],
            "instructions": """
            Search the web and answer the question for someone who will HEAR the answer. \
            One to three short plain sentences. No markdown, headings, lists, links or citations. \
            Lead with the answer itself. The current time is \(now) (\(TimeZone.current.identifier)).
            """,
            "input": question,
        ], timeout: 20)

        var text = ""
        var urls: [String] = []
        for item in raw["output"] as? [[String: Any]] ?? [] where item["type"] as? String == "message" {
            for part in item["content"] as? [[String: Any]] ?? [] {
                if let t = part["text"] as? String { text += t }
                for a in part["annotations"] as? [[String: Any]] ?? [] {
                    if let u = a["url"] as? String { urls.append(u) }
                }
            }
        }
        let answer = Self.speakable(text)
        guard !answer.isEmpty else { throw BrainError.malformedResponse("web search: empty answer") }

        var seen = Set<String>()
        let hosts = urls.compactMap { URL(string: $0)?.host?.replacingOccurrences(of: "www.", with: "") }
            .filter { seen.insert($0).inserted }
        return WebAnswer(answer: answer, sources: Array(hosts.prefix(3)))
    }

    // MARK: - Cleanup

    /// Drop a ``` fence the model sometimes wraps around rewritten text.
    static func stripFences(_ s: String) -> String {
        var t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.hasPrefix("```") {
            var lines = t.components(separatedBy: "\n")
            lines.removeFirst()
            if lines.last?.trimmingCharacters(in: .whitespaces).hasPrefix("```") == true { lines.removeLast() }
            t = lines.joined(separator: "\n")
        }
        return t
    }

    /// Markdown → plain speech: drop links, headings, list markers, emphasis
    /// and citation brackets, keep the first three sentences.
    static func speakable(_ s: String) -> String {
        var t = s
        // [label](url) → label, and bare (domain.com) citations → nothing.
        t = t.replacingOccurrences(of: #"\[([^\]]+)\]\([^)]+\)"#, with: "$1", options: .regularExpression)
        t = t.replacingOccurrences(of: #"\(\s*[\w.-]+\.[a-z]{2,}[^)]*\)"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"https?://\S+"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"(?m)^\s*(#+|[*\-•]|\d+\.)\s+"#, with: "", options: .regularExpression)
        t = t.replacingOccurrences(of: #"[*_`#]"#, with: "", options: .regularExpression)
        // Join lines so sentence splitting works across them.
        let lines = t.components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
        t = lines.map { line in
            line.last.map { ".!?:".contains($0) } == true ? line : line + "."
        }.joined(separator: " ")
        t = t.replacingOccurrences(of: #"\s{2,}"#, with: " ", options: .regularExpression)
            .replacingOccurrences(of: " .", with: ".")

        var sentences: [String] = []
        t.enumerateSubstrings(in: t.startIndex..., options: .bySentences) { sub, _, _, stop in
            if let sub { sentences.append(sub.trimmingCharacters(in: .whitespaces)) }
            if sentences.count == 3 { stop = true }
        }
        return (sentences.isEmpty ? t : sentences.joined(separator: " "))
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
