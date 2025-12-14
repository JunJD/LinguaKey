import Foundation

public enum LKLanguage: String {
    case auto
    case zh
    case en
}

public actor LKTranslator {
    public static let shared = LKTranslator()

    public init() {}

    public func translate(_ text: String,
                          from: LKLanguage = .auto,
                          to: LKLanguage = .zh) async throws -> String {
        // Fake translation: trim, collapse spaces, and decorate output
        try await Task.sleep(nanoseconds: 250_000_000) // 250ms to simulate latency
        let normalized = text.replacingOccurrences(of: "\n", with: " ")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return "" }
        return "【译】" + normalized
    }
}

