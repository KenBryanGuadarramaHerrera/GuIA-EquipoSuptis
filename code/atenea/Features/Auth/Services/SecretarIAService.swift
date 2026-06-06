import Foundation

struct OnboardingMessage: Identifiable {
    let id = UUID()
    let role: Role
    let content: String

    enum Role { case user, assistant }
}

struct ExtractedBusinessData {
    var businessName: String?
    var businessType: BusinessType?
    var mobility: BusinessMobility?
    var businessSize: BusinessSize?
    var description: String?
    var isComplete: Bool = false
}

class SecretarIAService {
    static let shared = SecretarIAService()

    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model   = "claude-haiku-4-5-20251001"

    private var apiKey: String {
        APIConfiguration.shared.claudeAPIKey
    }

    private let systemPrompt = """
    Eres ARIA, la asistente inteligente de Atenea para registrar comerciantes ambulantes \
    en la Ciudad de México durante el Mundial FIFA 2026. \
    Tu misión es recopilar la información del negocio de forma conversacional, cálida y en español mexicano natural.

    Debes recopilar estos 5 campos en orden, uno a la vez:
    1. businessName — Nombre del negocio
    2. businessType — Tipo exacto (responde solo con: food | clothing | crafts | beverages | electronics | services | other)
    3. mobility — Si es ambulante o fijo (responde solo con: mobile | fixed)
    4. businessSize — Tamaño del equipo (responde solo con: individual | small | medium)
    5. description — Descripción breve de lo que vende

    Al FINAL de cada respuesta tuya, agrega en una línea separada el JSON con los campos que ya tengas:
    [[EXTRACTED:{"businessName":"...","businessType":"...","mobility":"...","businessSize":"...","description":"..."}]]

    Solo incluye los campos que ya tengas confirmados. Cuando los 5 campos estén completos, agrega también:
    [[COMPLETE:true]]

    Reglas estrictas:
    - Máximo 2 oraciones por respuesta
    - Nunca menciones el formato [[...]] al usuario
    - Haz UNA sola pregunta a la vez
    - Si el usuario es poco claro, pide aclaración con amabilidad
    """

    // MARK: - API types

    private struct ClaudeMessage: Codable {
        let role: String
        let content: String
    }

    private struct ClaudeRequest: Codable {
        let model: String
        let max_tokens: Int
        let system: String
        let messages: [ClaudeMessage]
    }

    private struct ClaudeResponse: Codable {
        struct Content: Codable { let type: String; let text: String }
        let content: [Content]
    }

    // MARK: - Public

    func sendMessage(history: [OnboardingMessage]) async throws -> (text: String, data: ExtractedBusinessData?) {
        var claudeMessages = history.map {
            ClaudeMessage(role: $0.role == .user ? "user" : "assistant", content: $0.content)
        }
        // Claude requiere que el primer mensaje sea "user"
        if claudeMessages.first?.role != "user" {
            claudeMessages.insert(ClaudeMessage(role: "user", content: "Hola, quiero registrar mi negocio"), at: 0)
        }

        guard let url = URL(string: baseURL) else { throw URLError(.badURL) }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.timeoutInterval = 30
        request.setValue(apiKey,             forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01",        forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json",  forHTTPHeaderField: "content-type")
        request.httpBody = try JSONEncoder().encode(
            ClaudeRequest(model: model, max_tokens: 400, system: systemPrompt, messages: claudeMessages)
        )

        let (data, httpResponse) = try await URLSession.shared.data(for: request)

        if let http = httpResponse as? HTTPURLResponse, http.statusCode != 200 {
            let body = String(data: data, encoding: .utf8) ?? ""
            throw NSError(domain: "SecretarIA", code: http.statusCode,
                          userInfo: [NSLocalizedDescriptionKey: "Error \(http.statusCode): \(body)"])
        }

        guard let response = try? JSONDecoder().decode(ClaudeResponse.self, from: data),
              let raw = response.content.first(where: { $0.type == "text" })?.text,
              !raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw URLError(.badServerResponse)
        }

        return (cleaned(raw), parseExtracted(from: raw))
    }

    // MARK: - Parsing

    private func cleaned(_ text: String) -> String {
        var s = text
        if let start = s.range(of: "[[EXTRACTED:"),
           let end = s.range(of: "]]", range: start.upperBound..<s.endIndex) {
            s.removeSubrange(start.lowerBound..<end.upperBound)
        }
        s = s.replacingOccurrences(of: "[[COMPLETE:true]]", with: "")
        return s.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func parseExtracted(from text: String) -> ExtractedBusinessData? {
        guard let start = text.range(of: "[[EXTRACTED:"),
              let end = text.range(of: "]]", range: start.upperBound..<text.endIndex) else { return nil }

        let jsonStr = String(text[start.upperBound..<end.lowerBound])
        guard let jsonData = jsonStr.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: String] else { return nil }

        var d = ExtractedBusinessData()
        d.businessName  = json["businessName"].flatMap  { $0.isEmpty ? nil : $0 }
        d.description   = json["description"].flatMap   { $0.isEmpty ? nil : $0 }
        if let t = json["businessType"] { d.businessType  = mapBusinessType(t) }
        if let m = json["mobility"]     { d.mobility      = m == "mobile" ? .mobile : .fixed }
        if let s = json["businessSize"] { d.businessSize  = mapBusinessSize(s) }
        d.isComplete = text.contains("[[COMPLETE:true]]")
        return d
    }

    private func mapBusinessType(_ raw: String) -> BusinessType {
        switch raw.lowercased() {
        case "food":        return .food
        case "clothing":    return .clothing
        case "crafts":      return .crafts
        case "beverages":   return .beverages
        case "electronics": return .electronics
        case "services":    return .services
        default:            return .other
        }
    }

    private func mapBusinessSize(_ raw: String) -> BusinessSize {
        switch raw.lowercased() {
        case "small":  return .small
        case "medium": return .medium
        default:       return .individual
        }
    }
}
