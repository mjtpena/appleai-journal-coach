import Foundation

struct ChatMessage: Codable { let role: String; let content: String }

struct ChatRequest: Codable {
    let model: String
    let messages: [ChatMessage]
    let maxTokens: Int
    let temperature: Double

    enum CodingKeys: String, CodingKey {
        case model, messages
        case maxTokens = "max_tokens"
        case temperature
    }
}

struct ChatResponse: Codable {
    struct Choice: Codable {
        struct Msg: Codable { let content: String }
        let message: Msg
    }
    let choices: [Choice]
}

class AICoachService {
    static let shared = AICoachService()
    private let url = URL(string: "https://api.openai.com/v1/chat/completions")!

    func respond(to entry: String, mood: Int, userName: String, apiKey: String) async throws -> String {
        let system = """
        You are Mia, a warm empathetic AI journaling coach. Respond to journal entries with:
        1. 1-2 sentences of genuine empathetic reflection
        2. One gentle insight about patterns or strengths
        3. One open-ended follow-up question
        Keep under 100 words. User: \(userName). Mood: \(mood)/5.
        """
        let req = ChatRequest(
            model: "gpt-4o-mini",
            messages: [
                ChatMessage(role: "system", content: system),
                ChatMessage(role: "user", content: entry)
            ],
            maxTokens: 200,
            temperature: 0.8
        )

        var urlReq = URLRequest(url: url)
        urlReq.httpMethod = "POST"
        urlReq.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        urlReq.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlReq.httpBody = try JSONEncoder().encode(req)
        let (data, _) = try await URLSession.shared.data(for: urlReq)
        return try JSONDecoder().decode(ChatResponse.self, from: data).choices.first?.message.content ?? ""
    }
}
