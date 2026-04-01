import Foundation

/// Calls the Claude API to reframe / check text.
enum AIService {

    struct APIError: LocalizedError {
        let message: String
        var errorDescription: String? { message }
    }

    /// Send text to Claude and get the reframed result.
    static func reframe(text: String, mode: ReframeMode) async throws -> String {
        let apiKey = Settings.shared.apiKey
        guard !apiKey.isEmpty else {
            throw APIError(message: "No API key set. Open Settings (⌘,) and enter your Anthropic API key.")
        }

        let systemPrompt = """
        You are a concise text assistant embedded in a macOS utility. \
        The user will give you text they selected in another app. \
        Your job: \(mode.instruction). \
        Reply ONLY with the improved text — no explanations, no quotes, no markdown. \
        Preserve the original language unless asked otherwise. \
        Keep the same approximate length unless the mode requires otherwise.
        """

        let body: [String: Any] = [
            "model": Settings.shared.model,
            "max_tokens": 4096,
            "system": systemPrompt,
            "messages": [
                ["role": "user", "content": text]
            ]
        ]

        var request = URLRequest(url: URL(string: "https://api.anthropic.com/v1/messages")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        request.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw APIError(message: "Invalid response from API.")
        }

        guard http.statusCode == 200 else {
            let errorBody = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw APIError(message: "API error (\(http.statusCode)): \(errorBody)")
        }

        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let content = json["content"] as? [[String: Any]],
              let firstBlock = content.first,
              let resultText = firstBlock["text"] as? String else {
            throw APIError(message: "Could not parse API response.")
        }

        return resultText
    }
}
