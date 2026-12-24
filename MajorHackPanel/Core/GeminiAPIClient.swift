import Foundation

public struct GeminiUsage: Codable {
    public var promptTokenCount: Int?
    public var candidatesTokenCount: Int?
    public var totalTokenCount: Int?
}

public struct GeminiResponse {
    public let text: String
    public let model: String
    public let usage: GeminiUsage?
}

public enum GeminiAPIError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case httpError(Int, String)
    case emptyResponse
    case network(String)

    public var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "مفتاح Google Gemini API غير مضاف. أضفه من الإعدادات ← Gemini API (يُحفظ في Keychain)."
        case .invalidURL:
            return "رابط API أو اسم النموذج غير صالح."
        case .httpError(let code, let body):
            return "خطأ من Gemini API (HTTP \(code)): \(body.prefix(240))"
        case .emptyResponse:
            return "لم يُعد الخادم نصاً في الاستجابة."
        case .network(let msg):
            return "تعذّر الاتصال: \(msg)"
        }
    }
}

public final class GeminiAPIClient {
    private let session: URLSession
    private let baseURL = "https://generativelanguage.googleapis.com/v1beta"

    public init(timeout: TimeInterval = 35) {
        let cfg = URLSessionConfiguration.default
        cfg.timeoutIntervalForRequest = timeout
        cfg.timeoutIntervalForResource = timeout + 15
        self.session = URLSession(configuration: cfg)
    }

    public func listModels(apiKey: String) async throws -> [String] {
        guard !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw GeminiAPIError.missingAPIKey
        }
        guard let url = URL(string: "\(baseURL)/models?pageSize=100") else {
            throw GeminiAPIError.invalidURL
        }
        var req = URLRequest(url: url)
        req.httpMethod = "GET"
        req.setValue(apiKey, forHTTPHeaderField: "x-goog-api-key")

        let (data, resp) = try await session.data(for: req)
        let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard (200...299).contains(code) else {
            throw GeminiAPIError.httpError(code, String(data: data, encoding: .utf8) ?? "")
        }
        struct ModelsEnvelope: Decodable {
            struct ModelInfo: Decodable {
                let name: String
                let supportedGenerationMethods: [String]?
            }
            let models: [ModelInfo]?
        }
        let decoded = try JSONDecoder().decode(ModelsEnvelope.self, from: data)
        return (decoded.models ?? [])
            .filter { ($0.supportedGenerationMethods ?? []).contains("generateContent") }
            .map { $0.name.replacingOccurrences(of: "models/", with: "") }
            .sorted()
    }

    public func generate(
        apiKey: String,
        agent: AgentConfig,
        history: [AgentMessage],
        userPrompt: String
    ) async throws -> GeminiResponse {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedKey.isEmpty else { throw GeminiAPIError.missingAPIKey }

        let safeModel = agent.model.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let url = URL(string: "\(baseURL)/models/\(safeModel):generateContent") else {
            throw GeminiAPIError.invalidURL
        }

        var contents: [[String: Any]] = []
        for msg in history.suffix(8) where msg.role == "user" || msg.role == "model" {
            contents.append([
                "role": msg.role,
                "parts": [["text": msg.text]]
            ])
        }
        contents.append([
            "role": "user",
            "parts": [["text": userPrompt]]
        ])

        let payload: [String: Any] = [
            "system_instruction": ["parts": [["text": agent.systemInstruction]]],
            "contents": contents,
            "generationConfig": [
                "temperature": agent.temperature,
                "maxOutputTokens": agent.maxTokens
            ]
        ]

        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(trimmedKey, forHTTPHeaderField: "x-goog-api-key")
        req.httpBody = try JSONSerialization.data(withJSONObject: payload)

        do {
            let (data, resp) = try await session.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            guard (200...299).contains(code) else {
                throw GeminiAPIError.httpError(code, String(data: data, encoding: .utf8) ?? "")
            }
            struct Envelope: Decodable {
                struct Candidate: Decodable {
                    struct Content: Decodable {
                        struct Part: Decodable { let text: String? }
                        let parts: [Part]?
                    }
                    let content: Content?
                }
                let candidates: [Candidate]?
                let usageMetadata: GeminiUsage?
            }
            let env = try JSONDecoder().decode(Envelope.self, from: data)
            let text = env.candidates?.first?.content?.parts?.compactMap { $0.text }.joined(separator: "\n") ?? ""
            guard !text.isEmpty else { throw GeminiAPIError.emptyResponse }
            return GeminiResponse(text: text, model: safeModel, usage: env.usageMetadata)
        } catch let e as GeminiAPIError {
            throw e
        } catch {
            throw GeminiAPIError.network(error.localizedDescription)
        }
    }
}
