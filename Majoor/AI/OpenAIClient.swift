import Foundation

final class OpenAIClient {
    private let session: URLSession
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
        let cfg = URLSessionConfiguration.default
        // A voice request that hasn't answered in ~15 s isn't coming back;
        // fail fast and say why instead of leaving the notch "thinking".
        cfg.timeoutIntervalForRequest = 15
        cfg.timeoutIntervalForResource = 25
        self.session = URLSession(configuration: cfg)
    }

    // MARK: - Transcription

    /// POST audio to /v1/audio/transcriptions and return the transcript text.
    /// Default model is `gpt-4o-mini-transcribe` per MASTER_PLAN §5.
    func transcribe(fileURL: URL,
                    model: String = "gpt-4o-mini-transcribe",
                    language: String? = "en") async throws -> String {
        let endpoint = URL(string: "https://api.openai.com/v1/audio/transcriptions")!
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")

        let boundary = "Boundary-\(UUID().uuidString)"
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        let audio = try Data(contentsOf: fileURL)
        guard audio.count > 256 else { throw OpenAIError.tooShort }

        var body = Data()
        func add(_ s: String) { body.append(s.data(using: .utf8)!) }

        add("--\(boundary)\r\n")
        add("Content-Disposition: form-data; name=\"model\"\r\n\r\n")
        add("\(model)\r\n")

        add("--\(boundary)\r\n")
        add("Content-Disposition: form-data; name=\"response_format\"\r\n\r\n")
        add("json\r\n")

        // Whisper-style prompt biasing — Whisper / gpt-4o-mini-transcribe both
        // accept a `prompt` field that biases decoding toward these tokens.
        add("--\(boundary)\r\n")
        add("Content-Disposition: form-data; name=\"prompt\"\r\n\r\n")
        add(Self.vocabularyHint + "\r\n")

        if let language {
            add("--\(boundary)\r\n")
            add("Content-Disposition: form-data; name=\"language\"\r\n\r\n")
            add("\(language)\r\n")
        }

        add("--\(boundary)\r\n")
        add("Content-Disposition: form-data; name=\"file\"; filename=\"\(fileURL.lastPathComponent)\"\r\n")
        add("Content-Type: audio/m4a\r\n\r\n")
        body.append(audio)
        add("\r\n--\(boundary)--\r\n")

        req.httpBody = body

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw OpenAIError.noHTTPResponse }
        guard (200..<300).contains(http.statusCode) else {
            let bodyStr = String(data: data, encoding: .utf8) ?? "<no body>"
            throw OpenAIError.http(http.statusCode, bodyStr)
        }
        struct Resp: Decodable { let text: String }
        let resp = try JSONDecoder().decode(Resp.self, from: data)
        let text = resp.text.trimmingCharacters(in: .whitespacesAndNewlines)
        if Self.isHintEcho(text) {
            Log.warn("Transcript echoed the vocabulary hint (silence or noise); dropping it.")
            return ""
        }
        return text
    }

    /// Words that bias transcription toward app and site names.
    static let vocabularyHint = "Majoor, Gmail, GitHub, VS Code, Visual Studio Code, Safari, Chrome, Arc, Firefox, Brave, Cmd, Ctrl, Opt, YouTube, LinkedIn, Spotify, Notes, Calendar, Terminal, Finder, Reddit, Hacker News."

    /// On silence or noise the model sometimes returns the prompt itself.
    /// A transcript that is mostly hint words (4+ of them, and they make up
    /// at least 60% of its comma-separated parts) is treated as empty.
    static func isHintEcho(_ text: String) -> Bool {
        func parts(_ s: String) -> [String] {
            s.lowercased()
                .split(whereSeparator: { $0 == "," || $0 == "." })
                .map { $0.trimmingCharacters(in: .whitespaces) }
                .filter { !$0.isEmpty }
        }
        let hint = Set(parts(vocabularyHint))
        let got = parts(text)
        guard got.count >= 4 else { return false }
        let hits = got.filter { hint.contains($0) }.count
        return hits >= 4 && Double(hits) / Double(got.count) >= 0.6
    }

    // MARK: - Text to speech

    /// POST text to /v1/audio/speech and return the MP3 bytes.
    /// `instructions` steers tone/pace (gpt-4o-mini-tts only).
    func speech(text: String,
                voice: String,
                instructions: String,
                model: String = "gpt-4o-mini-tts",
                timeout: TimeInterval = 8) async throws -> Data {
        let endpoint = URL(string: "https://api.openai.com/v1/audio/speech")!
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.timeoutInterval = timeout
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: [
            "model": model,
            "voice": voice,
            "input": text,
            "instructions": instructions,
            "response_format": "mp3"
        ])

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw OpenAIError.noHTTPResponse }
        guard (200..<300).contains(http.statusCode) else {
            let bodyStr = String(data: data, encoding: .utf8) ?? "<no body>"
            throw OpenAIError.http(http.statusCode, bodyStr)
        }
        guard data.count > 128 else { throw OpenAIError.tooShort }
        return data
    }

    // MARK: - Agent loop (OpenAI's canonical 5-step pattern)

    /// Run the full chat-with-tools agent loop and return the final spoken text.
    ///
    /// MASTER_PLAN §1 / §10:
    /// - `tool_choice = "auto"` — model can reply with text OR call tools.
    /// - `temperature = 0` — deterministic tool routing.
    /// - Bounded at 3 iterations.
    /// - Tool execution happens inside this method; tool results are appended
    ///   back as `role: "tool"` messages, then the model is re-queried for the
    ///   final spoken reply.
    func chat(transcript: String,
              history: [Turn] = [],
              memoryInjection: String = "",
              model: String = "gpt-4o-mini",
              maxIterations: Int = 3) async throws -> ChatResult {
        var actions: [ChatResult.Action] = []

        var messages: [[String: Any]] = [
            ["role": "system", "content": SystemPrompt.text]
        ]
        if !memoryInjection.isEmpty {
            messages.append(["role": "system", "content": memoryInjection])
        }
        for turn in history {
            messages.append(["role": "user",      "content": turn.userTranscript])
            messages.append(["role": "assistant", "content": turn.assistantReply])
        }
        if let shortcuts = ShortcutsCatalog.shared.promptBlock() {
            messages.append(["role": "system", "content": shortcuts])
        }
        messages.append(["role": "user", "content": transcript])

        let started = Date()
        var calls = 0
        func done(_ reply: String, fast: Bool = false) -> ChatResult {
            let ms = Int(Date().timeIntervalSince(started) * 1000)
            Log.info("Chat: \(calls) call(s), \(ms) ms\(fast ? " (fast reply)" : "")")
            return ChatResult(reply: reply, actions: actions)
        }

        for iteration in 0..<maxIterations {
            let body: [String: Any] = [
                "model": model,
                "messages": messages,
                "tools": Tools.all,
                "tool_choice": "auto",
                "temperature": 0
            ]
            let raw = try await postChatCompletion(body: body)
            calls += 1

            guard let choices = raw["choices"] as? [[String: Any]],
                  let first = choices.first,
                  let message = first["message"] as? [String: Any] else {
                throw BrainError.malformedResponse("no choices/message")
            }

            // 1) Append the assistant message VERBATIM so the next round preserves tool_calls.
            messages.append(reconstructAssistantMessage(message))

            // 2) Did the model call any tools?
            let toolCalls = parseToolCalls(message["tool_calls"])
            if toolCalls.isEmpty {
                // Plain text reply → that's the spoken text.
                let content = (message["content"] as? String ?? "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if content.isEmpty {
                    Log.warn("Model returned no text and no tools on iteration \(iteration + 1).")
                    return done("Sorry, I didn't get that.")
                }
                // The model sometimes writes a tool call as text, copying the
                // few-shot format ("timer(action=…)"). Never speak that: ask
                // it once more to make the real call.
                if Self.looksLikeToolCallText(content), iteration + 1 < maxIterations {
                    Log.warn("Model wrote a tool call as text; re-asking: \(content)")
                    messages.append(["role": "system",
                                     "content": "You wrote a function call as text. Make that call with tool calling instead, or reply in plain spoken words."])
                    continue
                }
                if Self.looksLikeToolCallText(content) {
                    return done("Sorry, I didn't get that.")
                }
                return done(content)
            }

            // 3) Execute each tool, append a tool result message per call.
            var results: [ToolResult] = []
            for call in toolCalls {
                Log.info("Tool: \(call.name)  args: \(call.arguments)")
                let result = await ToolExecutor.execute(call)
                Log.info("Result: \(result.summary) (ok=\(result.ok))")
                results.append(result)
                actions.append(.init(summary: result.summary, ok: result.ok))
                messages.append([
                    "role": "tool",
                    "tool_call_id": call.id,
                    "content": result.summary
                ])
            }

            // 4) Fast reply (#12): one simple action that worked already
            // carries its own spoken line, so skip the second chat call.
            // Failures, several calls and answers still go back to the model.
            if let reply = Self.fastReply(for: results) {
                return done(reply, fast: true)
            }
            // Loop — the model gets to see the tool results and produce a final reply.
        }

        Log.warn("Agent loop hit iteration cap (\(maxIterations)).")
        return done("Sorry, I got stuck.")
    }

    /// UserDefaults `fastReplies` (default on). Debug: `fastreplies:on|off`,
    /// to compare latency with and without the second call.
    static let fastRepliesKey = "fastReplies"
    static var fastRepliesEnabled: Bool {
        UserDefaults.standard.object(forKey: fastRepliesKey) as? Bool ?? true
    }

    /// The spoken line to use without a second model call, or nil.
    static func fastReply(for results: [ToolResult], enabled: Bool = fastRepliesEnabled) -> String? {
        guard enabled, results.count == 1, let r = results.first, r.ok,
              let spoken = r.spoken?.trimmingCharacters(in: .whitespacesAndNewlines),
              !spoken.isEmpty else { return nil }
        return spoken
    }

    // MARK: - HTTP helper

    /// "timer(action=\"start\")" or "read_clipboard()" where a spoken reply belongs.
    static func looksLikeToolCallText(_ text: String) -> Bool {
        let names = Tools.all.compactMap { ($0["function"] as? [String: Any])?["name"] as? String }
        let t = text.trimmingCharacters(in: CharacterSet(charactersIn: "` \n"))
        return names.contains { t.hasPrefix($0 + "(") }
    }

    func postChatCompletion(body: [String: Any]) async throws -> [String: Any] {
        try await postJSON(path: "chat/completions", body: body)
    }

    /// POST a JSON body to `https://api.openai.com/v1/<path>` and return the
    /// decoded JSON object.
    func postJSON(path: String, body: [String: Any], timeout: TimeInterval? = nil) async throws -> [String: Any] {
        let endpoint = URL(string: "https://api.openai.com/v1/\(path)")!
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        if let timeout { req.timeoutInterval = timeout }
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await session.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw OpenAIError.noHTTPResponse }
        guard (200..<300).contains(http.statusCode) else {
            let bodyStr = String(data: data, encoding: .utf8) ?? "<no body>"
            throw OpenAIError.http(http.statusCode, bodyStr)
        }
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw BrainError.malformedResponse("not a JSON object")
        }
        return json
    }

    // MARK: - Message reconstruction

    /// Build the exact message dict to append for the next round. We MUST keep
    /// `tool_calls` exactly as the model produced them — content can be omitted
    /// or null when tool_calls is present.
    private func reconstructAssistantMessage(_ message: [String: Any]) -> [String: Any] {
        var out: [String: Any] = ["role": "assistant"]
        if let toolCalls = message["tool_calls"] {
            out["tool_calls"] = toolCalls
            // When tool_calls present, content may legitimately be null.
            if let content = message["content"] as? String, !content.isEmpty {
                out["content"] = content
            }
        } else {
            out["content"] = message["content"] as? String ?? ""
        }
        return out
    }

    private func parseToolCalls(_ raw: Any?) -> [ToolCall] {
        guard let array = raw as? [[String: Any]] else { return [] }
        return array.compactMap { entry in
            guard let id = entry["id"] as? String,
                  let function = entry["function"] as? [String: Any],
                  let name = function["name"] as? String,
                  let argsString = function["arguments"] as? String else { return nil }
            let args: [String: Any]
            if let data = argsString.data(using: .utf8),
               let parsed = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                args = parsed
            } else {
                args = [:]
            }
            return ToolCall(id: id, name: name, arguments: args)
        }
    }
}

enum OpenAIError: Error, LocalizedError {
    case tooShort
    case noHTTPResponse
    case http(Int, String)

    var errorDescription: String? {
        switch self {
        case .tooShort:        return "Audio too short."
        case .noHTTPResponse:  return "No HTTP response."
        case .http(let code, let body): return "HTTP \(code): \(body)"
        }
    }
}
