import AppKit
import Foundation
import NaturalLanguage
struct LanguagePreference {
    static func source(for text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let letters = trimmed.unicodeScalars.filter { CharacterSet.letters.contains($0) }
        guard letters.count >= 2 else { return nil }

        let recognizer = NLLanguageRecognizer()
        recognizer.processString(trimmed)
        // Keep the model unrestricted so unsupported languages are not coerced into supported ones.
        let hypotheses = recognizer.languageHypotheses(withMaximum: 3)
        guard let language = recognizer.dominantLanguage, let confidence = hypotheses[language] else {
            return englishWordFallback(trimmed)
        }

        let runnerUp = hypotheses.filter { $0.key != language }.values.max() ?? 0
        let letterText = String(String.UnicodeScalarView(letters))
        let hanOnly = letterText.range(of: #"^\p{Han}+$"#, options: .regularExpression) != nil
        if hanOnly, letters.count <= 8 {
            let simplified = hypotheses[.simplifiedChinese] ?? 0
            let traditional = hypotheses[.traditionalChinese] ?? 0
            // The two Chinese variants share a target. Pool their evidence before
            // deciding whether to select a Chinese route for a short Han-only input.
            if simplified + traditional >= 0.85 {
                return (simplified >= traditional ? NLLanguage.simplifiedChinese : .traditionalChinese).rawValue
            }
            let minimumConfidence = letters.count <= 3 ? 0.95 : 0.85
            return confidence >= minimumConfidence ? language.rawValue : nil
        }

        // Short English words often have a lower top score even with a clear lead.
        // Require that lead as well as the score, and do not promote English over another language.
        let minimumConfidence = language == .english ? 0.40 : 0.50
        if confidence >= minimumConfidence, confidence - runnerUp >= 0.15 {
            return language.rawValue
        }
        return englishWordFallback(trimmed)
    }

    private static func englishWordFallback(_ text: String) -> String? {
        // Preserve the English lookup experience for an isolated short word.
        // A dictionary match is a default for weak evidence, even if languages share the word.
        let word = text.trimmingCharacters(in: CharacterSet.punctuationCharacters.union(.whitespaces))
        guard word.range(of: #"^[A-Za-z]{2,12}$"#, options: .regularExpression) != nil else { return nil }

        var wordCount = 0
        let misspelling = NSSpellChecker.shared.checkSpelling(
            of: word.lowercased(), startingAt: 0, language: "en", wrap: false,
            inSpellDocumentWithTag: 0, wordCount: &wordCount
        )
        return wordCount == 1 && misspelling.location == NSNotFound ? NLLanguage.english.rawValue : nil
    }
    static func target(for source: String?) -> String {
        source?.hasPrefix("zh") == true ? "en" : "zh-Hans"
    }
    static func name(_ code: String) -> String {
        Locale.current.localizedString(forIdentifier: code) ?? code
    }
}
