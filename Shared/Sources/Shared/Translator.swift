import Foundation

public enum LKLanguage: String {
    case auto
    case zh
    case en
}

public actor LKTranslator {
    public static let shared = LKTranslator()

    public init() {}

    /// Translate text using a public LibreTranslate endpoint.
    /// Falls back to echoing the normalized text if the call fails.
    public func translate(_ text: String,
                          from: LKLanguage = .auto,
                          to: LKLanguage = .zh) async throws -> String {
        let normalized = text
            .replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard !normalized.isEmpty else { return "" }

        // Map languages to LibreTranslate codes
        func map(_ lang: LKLanguage) -> String {
            switch lang {
            case .auto: return "auto"
            case .en: return "en"
            case .zh: return "zh"
            }
        }

        // Prepare request
        struct Body: Encodable { let q: String; let source: String; let target: String; let format: String }
        struct Resp: Decodable { let translatedText: String? }

        let url = URL(string: "https://libretranslate.de/translate")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.addValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = Body(q: normalized, source: map(from), target: map(to), format: "text")
        req.httpBody = try JSONEncoder().encode(body)

        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            if let http = resp as? HTTPURLResponse, (200..<300).contains(http.statusCode) {
                if let decoded = try? JSONDecoder().decode(Resp.self, from: data), let out = decoded.translatedText, !out.isEmpty {
                    return out
                }
            }
        } catch {
            // Ignore and fall through to fallback
        }

        // Fallback: prefix to indicate failure but keep UX usable
        return "【译】" + normalized
    }
}
